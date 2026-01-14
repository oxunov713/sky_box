import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

class OccupiedLockersPage extends StatefulWidget {
  const OccupiedLockersPage({Key? key}) : super(key: key);

  @override
  State<OccupiedLockersPage> createState() => _OccupiedLockersPageState();
}

class _OccupiedLockersPageState extends State<OccupiedLockersPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  String _sortBy = 'number';
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    // MUHIM: initState da bir marta chaqirish
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_isInitialized) {
        _isInitialized = true;
        context.read<LockerListCubit>().loadOccupiedLockers();
      }
    });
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
    // Search tozalanganda occupied lockerlarni qayta yuklash
    context.read<LockerListCubit>().loadOccupiedLockers();
  }

  void _onSortChanged(String? value) {
    if (value == null || value == _sortBy) return;
    setState(() => _sortBy = value);
    context.read<LockerListCubit>().sortLockers(
      sortBy: value,
      ascending: value == 'number',
    );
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

    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<LockerListCubit, LockerListState>(
        builder: (context, state) {
          // MUHIM: State tekshirish - agar status filter active bo'lmasa, reload qilish
          if (state is LockerListLoaded) {
            if (state.statusFilter != LockerStatus.active && state.searchQuery.isEmpty) {
              // Noto'g'ri ma'lumotlar yuklangan, qayta yuklash kerak
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  context.read<LockerListCubit>().loadOccupiedLockers();
                }
              });
            }
          }

          return RefreshIndicator(
            onRefresh: () async {
              // Refresh qilganda occupied lockerlarni yuklash
              await context.read<LockerListCubit>().loadOccupiedLockers();
            },
            color: AppColors.accent,
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Search & Sort
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(isMobile ? 16 : 24),
                    child: _buildSearchAndSort(theme),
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

  Widget _buildSearchAndSort(ThemeData theme) {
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
              style: theme.textTheme.bodyMedium,
              decoration: InputDecoration(
                hintText: 'Band locker qidirish...',
                hintStyle: TextStyle(color: AppColors.textMuted),
                prefixIcon:
                Icon(Icons.search_rounded, color: AppColors.textMuted),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: Icon(Icons.clear,
                      color: AppColors.textMuted, size: 20),
                  onPressed: _clearSearch,
                )
                    : null,
                border: InputBorder.none,
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Sort
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderMedium),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _sortBy,
              icon: Icon(Icons.sort_rounded,
                  color: AppColors.textMuted, size: 20),
              style: theme.textTheme.bodyMedium,
              dropdownColor: AppColors.surfaceCard,
              items: const [
                DropdownMenuItem(value: 'number', child: Text('Raqam')),
                DropdownMenuItem(value: 'price', child: Text('Narx')),
              ],
              onChanged: _onSortChanged,
            ),
          ),
        ),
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
      // Faqat active (occupied) lockerlarni ko'rsatish
      if (state.lockers.isEmpty) {
        return SliverFillRemaining(child: _buildEmpty(state, theme));
      }
      return _buildGrid(state.lockers, size,
          isLoadingMore: state.isLoadingMore);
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
            Icon(Icons.error_outline_rounded,
                size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: AppColors.textMuted)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () =>
                  context.read<LockerListCubit>().loadOccupiedLockers(),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Qayta urinish'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(LockerListLoaded state, ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded,
              size: 64, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text(
            state.searchQuery.isEmpty
                ? 'Band locker topilmadi'
                : '"${state.searchQuery}" bo\'yicha topilmadi',
            style: theme.textTheme.titleLarge
                ?.copyWith(color: AppColors.textMuted),
          ),
          if (state.searchQuery.isNotEmpty) ...[
            const SizedBox(height: 16),
            TextButton(
              onPressed: _clearSearch,
              child: const Text('Barcha band lockerlarni ko\'rsatish'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGrid(List<LockerModel> lockers, Size size,
      {bool isLoadingMore = false}) {
    final isMobile = size.width < 600;
    final crossAxisCount = _getCrossAxisCount(size.width);

    final remainder = lockers.length % crossAxisCount;
    final placeholderCount =
    isLoadingMore && remainder > 0 ? crossAxisCount - remainder : 0;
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
        delegate: SliverChildBuilderDelegate(
              (context, index) {
            if (index < lockers.length) {
              final locker = lockers[index];
              return LockerTile(
                locker: locker,
                onTap: () => handleLockerTap(context, locker),
              );
            }
            return _buildSkeletonTile();
          },
          childCount: totalCount,
        ),
      ),
    );
  }

  Widget _buildSkeletonTile() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderMedium),
      ),
      child: _ShimmerEffect(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.borderMedium,
                  borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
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
                        color: AppColors.borderMedium,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Container(
                      height: 12,
                      width: 80,
                      decoration: BoxDecoration(
                        color: AppColors.borderMedium,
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