import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skybox/l10n/app_localizations.dart';
import '../utils/app_colors.dart';
import '../models/locker_model.dart';
import '../cubits/locker_list_cubit.dart';
import '../utils/validators.dart';
import 'components/locker_tile.dart';

// Shimmer Effect Widget
class _ShimmerEffect extends StatefulWidget {
  final Widget child;

  const _ShimmerEffect({required this.child});

  @override
  State<_ShimmerEffect> createState() => _ShimmerEffectState();
}

class _ShimmerEffectState extends State<_ShimmerEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    _animation = Tween<double>(begin: -2, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Opacity(
          opacity: 0.4 + (_animation.value + 2) * 0.15,
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class PremiumLockersPage extends StatefulWidget {
  const PremiumLockersPage({super.key});

  @override
  State<PremiumLockersPage> createState() => _PremiumLockersPageState();
}

class _PremiumLockersPageState extends State<PremiumLockersPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    context.read<LockerListCubit>().loadPremiumLockers();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    final threshold = maxScroll * 0.8;

    if (currentScroll >= threshold) {
      final cubit = context.read<LockerListCubit>();
      if (cubit.canLoadMore) {
        cubit.loadNextSearchPage();
      }
    }
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        context.read<LockerListCubit>().searchLockers(query);
      }
    });
  }

  void _clearSearch() {
    _searchController.clear();
    context.read<LockerListCubit>().searchLockers('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 600;
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<LockerListCubit, LockerListState>(
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () => context.read<LockerListCubit>().refresh(),
            color: AppColors.gold,
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Search & Sort Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(isMobile ? 16 : 24),
                    child: _buildSearchAndSort(theme, loc),
                  ),
                ),

                // Content
                _buildContent(state, theme, size),

                const SliverToBoxAdapter(child: SizedBox(height: 80)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchAndSort(ThemeData theme, AppLocalizations loc) {
    return Row(
      children: [
        // Search
        Expanded(
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderMedium),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: loc.searchHint,
                hintStyle: TextStyle(color: AppColors.textMuted),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppColors.gold.withOpacity(0.7),
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: AppColors.textMuted,
                          size: 20,
                        ),
                        onPressed: _clearSearch,
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
      ],
    );
  }

  Widget _buildContent(LockerListState state, ThemeData theme, Size size) {
    if (state is LockerListLoading && state.isFirstFetch) {
      return _buildSkeletonGrid(size);
    }

    if (state is LockerListError) {
      return SliverFillRemaining(child: _buildError(state.message, theme));
    }

    if (state is LockerListLoaded) {
      if (state.lockers.isEmpty) {
        return SliverFillRemaining(
          child: _buildEmpty(state, theme, AppLocalizations.of(context)!),
        );
      }
      return _buildGrid(
        state.lockers,
        size,
        isLoadingMore: state.isLoadingMore,
      );
    }

    return const SliverToBoxAdapter(child: SizedBox.shrink());
  }

  Widget _buildSkeletonGrid(Size size) {
    final isMobile = size.width < 600;
    final crossAxisCount = _getCrossAxisCount(size.width);
    final skeletonCount = crossAxisCount * 3;

    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          childAspectRatio: _getChildAspectRatio(size.width),
          crossAxisSpacing: _getSpacing(size.width),
          mainAxisSpacing: _getSpacing(size.width),
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => _buildSkeletonTile(),
          childCount: skeletonCount,
        ),
      ),
    );
  }

  Widget _buildError(String message, ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () =>
                  context.read<LockerListCubit>().loadPremiumLockers(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: Colors.black,
              ),
              child: Text(AppLocalizations.of(context)!.retryButton),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(
    LockerListLoaded state,
    ThemeData theme,
    AppLocalizations loc,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 64, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text(
            state.searchQuery.isEmpty
                ? loc.noPremiumLockers
                : loc.searchEmpty(state.searchQuery),
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.textMuted,
            ),
          ),
          if (state.searchQuery.isNotEmpty) ...[
            const SizedBox(height: 16),
            TextButton(
              onPressed: _clearSearch,
              child: Text(loc.showAllPremium),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGrid(
    List<LockerModel> lockers,
    Size size, {
    bool isLoadingMore = false,
  }) {
    final isMobile = size.width < 600;
    final crossAxisCount = _getCrossAxisCount(size.width);

    final remainder = lockers.length % crossAxisCount;
    final placeholderCount = isLoadingMore && remainder > 0
        ? crossAxisCount - remainder
        : 0;
    final totalCount = lockers.length + placeholderCount;

    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          childAspectRatio: _getChildAspectRatio(size.width),
          crossAxisSpacing: _getSpacing(size.width),
          mainAxisSpacing: _getSpacing(size.width),
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          if (index < lockers.length) {
            final locker = lockers[index];
            return LockerTile(
              locker: locker,
              onTap: () => handleLockerTap(context, locker),
            );
          }
          return _buildSkeletonTile();
        }, childCount: totalCount),
      ),
    );
  }

  Widget _buildSkeletonTile() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold.withOpacity(0.3)),
      ),
      child: _ShimmerEffect(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.gold.withOpacity(0.1),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Container(
                      height: 14,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.gold.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Container(
                      height: 12,
                      width: 80,
                      decoration: BoxDecoration(
                        color: AppColors.gold.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _getCrossAxisCount(double w) {
    if (w > 1600) return 7;
    if (w > 1400) return 6;
    if (w > 1200) return 5;
    if (w > 900) return 4;
    if (w > 700) return 3;
    return 2;
  }

  double _getChildAspectRatio(double w) {
    if (w > 1200) return 0.75;
    if (w > 900) return 0.78;
    if (w > 600) return 0.82;
    return 0.9;
  }

  double _getSpacing(double w) {
    if (w > 1200) return 20;
    if (w > 900) return 16;
    return 12;
  }
}
