import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../utils/app_colors.dart';
import 'components/side_menu.dart';

class HomePage extends StatefulWidget {
  final Widget child;

  const HomePage({Key? key, required this.child}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isSideMenuVisible = true; // SideMenu ko'rinishi

  void _toggleSideMenu() {
    setState(() {
      _isSideMenuVisible = !_isSideMenuVisible;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 1024;
    final isMobile = size.width <= 600;

    return SafeArea(
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: AppColors.background,
        drawer: !isDesktop
            ? Drawer(
          width: 280,
          child: SideMenu(onClose: () {
            // Mobile drawer yopilganda
            Navigator.pop(context);
          }),
        )
            : null,
        body: Row(
          children: [
            // Desktop sidebar
            if (isDesktop && _isSideMenuVisible)
              SideMenu(onClose: _toggleSideMenu),

            // Main content area
            Expanded(
              child: Column(
                children: [
                  // Top app bar for mobile/tablet
                  if (!isDesktop)
                    Container(
                      height: 64,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.surfaceCard.withOpacity(0.7),
                            AppColors.surface.withOpacity(0.7),
                          ],
                        ),
                        border: const Border(
                          bottom: BorderSide(color: AppColors.borderLight, width: 1),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 20,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 20),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.menu_rounded),
                              color: AppColors.textPrimary,
                              iconSize: 24,
                              onPressed: () {
                                _scaffoldKey.currentState?.openDrawer();
                              },
                            ),
                            const SizedBox(width: 12),
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                gradient: AppColors.premiumGradient,
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.accent.withOpacity(0.4),
                                    blurRadius: 12,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: const Icon(Icons.cloud, color: Colors.white, size: 18),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'SkyBox',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: isMobile ? 18 : 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Desktop uchun toggle button (agar sidebar yopilgan bo'lsa)
                  if (isDesktop && !_isSideMenuVisible)
                    Container(
                      height: 64,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.surfaceCard.withOpacity(0.7),
                            AppColors.surface.withOpacity(0.7),
                          ],
                        ),
                        border: const Border(
                          bottom: BorderSide(color: AppColors.borderLight, width: 1),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.menu_rounded),
                              color: AppColors.textPrimary,
                              iconSize: 24,
                              onPressed: _toggleSideMenu,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'SkyBox',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Page content
                  Expanded(
                    child: widget.child,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}