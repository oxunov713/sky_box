import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/app_colors.dart';
import '../../cubits/locale_cubit.dart';

class SideMenu extends StatefulWidget {
  final VoidCallback? onClose;

  const SideMenu({super.key, this.onClose});

  @override
  State<SideMenu> createState() => _SideMenuState();
}

class _SideMenuState extends State<SideMenu>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _widthAnim;

  bool _isCollapsed = false;

  List<_MenuItem> _getMenuItems(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return [
      _MenuItem(icon: Icons.home_rounded, label: loc.homePage, route: '/'),
      _MenuItem(
        icon: Icons.inbox_rounded,
        label: loc.emptyLockers,
        route: '/all-lockers',
      ),
      _MenuItem(
        icon: Icons.lock_rounded,
        label: loc.myLockers,
        route: '/occupied-lockers',
      ),
      _MenuItem(
        icon: Icons.star_rounded,
        label: loc.premiumLockers,
        route: '/premium-lockers',
      ),
      _MenuItem(
        icon: Icons.receipt_long_rounded,
        label: loc.orders,
        route: '/orders_page',
      ),
      _MenuItem(icon: Icons.help_rounded, label: loc.help, route: '/help'),
      _MenuItem(
        icon: Icons.support_agent,
        label: loc.support,
        route: '/support',
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _widthAnim = Tween<double>(begin: 240, end: 72).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _toggleMenu() {
    setState(() => _isCollapsed = !_isCollapsed);
    if (_isCollapsed) {
      _animController.forward();
    } else {
      _animController.reverse();
    }
    widget.onClose?.call();
  }

  void _onItemSelected(String route) {
    context.go(route);
    if (Scaffold.maybeOf(context)?.hasDrawer ?? false) {
      Navigator.pop(context);
    }
  }

  String _getCurrentRoute() {
    return GoRouterState.of(context).uri.path;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentRoute = _getCurrentRoute();
    final menuItems = _getMenuItems(context);

    return AnimatedBuilder(
      animation: _widthAnim,
      builder: (context, child) {
        return Container(
          width: _widthAnim.value,
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(
              right: BorderSide(
                color: AppColors.borderLight.withOpacity(0.5),
                width: 1,
              ),
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Header
                _buildHeader(theme),

                const SizedBox(height: 8),

                // Divider
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Divider(
                    color: AppColors.borderLight.withOpacity(0.3),
                    height: 1,
                  ),
                ),

                const SizedBox(height: 12),

                // Menu items
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: menuItems.length,
                    itemBuilder: (context, index) {
                      return _buildMenuItem(
                        menuItems[index],
                        theme,
                        currentRoute,
                      );
                    },
                  ),
                ),

                // Language Selector
                _buildLanguageSelector(),

                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
      child: Row(
        children: [
          // Logo
          GestureDetector(
            onTap: () => context.go('/'),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: AppColors.premiumGradient,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withOpacity(0.5),
                    blurRadius: 15,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: const Icon(
                Icons.cloud_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),

          // App name
          if (!_isCollapsed) ...[
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: () => context.go('/'),
                child: Text(
                  'SkyBox',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ],

          // Toggle button
          IconButton(
            onPressed: _toggleMenu,
            icon: AnimatedRotation(
              turns: _isCollapsed ? 0.5 : 0,
              duration: const Duration(milliseconds: 200),
              child: const Icon(
                Icons.chevron_left_rounded,
                color: AppColors.textMuted,
                size: 22,
              ),
            ),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.surfaceLight,
              padding: const EdgeInsets.all(8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(_MenuItem item, ThemeData theme, String currentRoute) {
    final isSelected = currentRoute == item.route;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: () => _onItemSelected(item.route),
          borderRadius: BorderRadius.circular(10),
          splashColor: AppColors.accent.withOpacity(0.1),
          highlightColor: AppColors.accent.withOpacity(0.05),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: _isCollapsed ? 14 : 12,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.accent.withOpacity(0.15)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: isSelected
                  ? Border.all(
                      color: AppColors.accent.withOpacity(0.3),
                      width: 1,
                    )
                  : null,
            ),
            child: Row(
              mainAxisAlignment: _isCollapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                Icon(
                  item.icon,
                  size: 20,
                  color: isSelected ? AppColors.accent : AppColors.textMuted,
                ),
                if (!_isCollapsed) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isSelected
                            ? AppColors.accent
                            : AppColors.textSecondary,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageSelector() {
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) {
        final currentLang = locale.languageCode;
        final loc = AppLocalizations.of(context)!;
        if (_isCollapsed) {
          // Collapsed state - show dropdown
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: PopupMenuButton<String>(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  currentLang.toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
              ),
              onSelected: (lang) {
                context.read<LocaleCubit>().changeLocale(lang);
              },
              itemBuilder: (context) => [
                _buildPopupMenuItem('uz', '🇺🇿 ${loc.uzbek}', currentLang),
                _buildPopupMenuItem('ru', '🇷🇺 ${loc.russian}', currentLang),
                _buildPopupMenuItem('en', '🇬🇧 ${loc.english}', currentLang),
              ],
            ),
          );
        }

        // Expanded state - show buttons
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight.withOpacity(0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderLight.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.language_rounded,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    loc.language,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                spacing: 12,
                children: [
                  _buildLanguageButton(
                    context,
                    'uz',
                    '🇺🇿',
                    currentLang == 'uz',
                  ),
                  _buildLanguageButton(
                    context,
                    'ru',
                    '🇷🇺',
                    currentLang == 'ru',
                  ),
                  _buildLanguageButton(
                    context,
                    'en',
                    '🇬🇧',
                    currentLang == 'en',
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  PopupMenuItem<String> _buildPopupMenuItem(
    String code,
    String label,
    String currentLang,
  ) {
    final isSelected = currentLang == code;
    return PopupMenuItem(
      value: code,
      child: Row(
        children: [
          Text(label),
          if (isSelected) ...[
            const Spacer(),
            Icon(Icons.check, color: AppColors.accent, size: 18),
          ],
        ],
      ),
    );
  }

  Widget _buildLanguageButton(
    BuildContext context,
    String languageCode,
    String flag,
    bool isSelected,
  ) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            context.read<LocaleCubit>().changeLocale(languageCode);
          },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.accent.withOpacity(0.15)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected
                    ? AppColors.accent.withOpacity(0.5)
                    : AppColors.borderLight.withOpacity(0.3),
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(flag, style: const TextStyle(fontSize: 20)),
                const SizedBox(height: 2),
                Text(
                  languageCode.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? AppColors.accent : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final String route;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.route,
  });
}
