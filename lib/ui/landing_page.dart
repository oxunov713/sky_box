// ui/landing_page.dart

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';


import '../l10n/app_localizations.dart';
import '../utils/app_colors.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({Key? key}) : super(key: key);

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 768;
    final isTablet = size.width >= 768 && size.width < 1024;
    final isDesktop = size.width >= 1024;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // HERO SECTION
          HeroSectionBuilder.build(
            context,
            l10n,
            isMobile,
            isTablet,
            _scrollController,
          ),

          // FEATURES SECTION
          _buildFeaturesSection(l10n, isMobile, isTablet, isDesktop),

          // HOW IT WORKS SECTION
          _buildHowItWorksSection(l10n, isMobile, isTablet),

          // CTA SECTION
          _buildCtaSection(context, l10n, isMobile, isTablet),

          // FOOTER SECTION
          _buildFooterSection(l10n, isMobile),
        ],
      ),
    );
  }

  // ==================== FEATURES SECTION ====================
  SliverToBoxAdapter _buildFeaturesSection(
      AppLocalizations l10n,
      bool isMobile,
      bool isTablet,
      bool isDesktop,
      ) {
    final features = [
      {
        'icon': Icons.security_rounded,
        'title': l10n.landingFeature1Title,
        'description': l10n.landingFeature1Description,
        'color': AppColors.success,
      },
      {
        'icon': Icons.phone_iphone_rounded,
        'title': l10n.landingFeature2Title,
        'description': l10n.landingFeature2Description,
        'color': AppColors.accent,
      },
      {
        'icon': Icons.cloud_done_rounded,
        'title': l10n.landingFeature3Title,
        'description': l10n.landingFeature3Description,
        'color': AppColors.cyan,
      },
      {
        'icon': Icons.flash_on_rounded,
        'title': l10n.landingFeature4Title,
        'description': l10n.landingFeature4Description,
        'color': AppColors.warning,
      },
      {
        'icon': Icons.storage_rounded,
        'title': l10n.landingFeature5Title,
        'description': l10n.landingFeature5Description,
        'color': AppColors.accentLight,
      },
      {
        'icon': Icons.workspace_premium_rounded,
        'title': l10n.landingFeature6Title,
        'description': l10n.landingFeature6Description,
        'color': AppColors.gold,
      },
    ];

    return SliverToBoxAdapter(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 20 : (isTablet ? 40 : 60),
          vertical: isMobile ? 60 : 80,
        ),
        color: AppColors.surface,
        child: Column(
          children: [
            // Section title
            Text(
              l10n.landingFeaturesTitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                fontSize: isMobile ? 28 : (isTablet ? 36 : 42),
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: isMobile ? 12 : 16),
            Container(
              constraints: BoxConstraints(maxWidth: 600),
              child: Text(
                l10n.landingFeaturesSubtitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: isMobile ? 14 : 16,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            SizedBox(height: isMobile ? 40 : 60),

            // Grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isMobile ? 1 : (isTablet ? 2 : 3),
                crossAxisSpacing: isMobile ? 16 : 24,
                mainAxisSpacing: isMobile ? 16 : 24,
                childAspectRatio: isMobile ? 1.3 : (isTablet ? 1.0 : 1.1),
              ),
              itemCount: features.length,
              itemBuilder: (context, index) {
                final feature = features[index];
                return _buildFeatureCard(feature, isMobile);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard(Map<String, dynamic> feature, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 20 : 24),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
        border: Border.all(color: AppColors.borderMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(isMobile ? 10 : 12),
            decoration: BoxDecoration(
              color: (feature['color'] as Color).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: (feature['color'] as Color).withOpacity(0.3),
              ),
            ),
            child: Icon(
              feature['icon'] as IconData,
              color: feature['color'] as Color,
              size: isMobile ? 24 : 28,
            ),
          ),
          SizedBox(height: isMobile ? 16 : 20),
          Text(
            feature['title'] as String,
            style: GoogleFonts.manrope(
              fontSize: isMobile ? 16 : 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: isMobile ? 8 : 12),
          Flexible(
            child: Text(
              feature['description'] as String,
              style: GoogleFonts.inter(
                color: AppColors.textSecondary,
                height: 1.5,
                fontSize: isMobile ? 13 : 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== HOW IT WORKS SECTION ====================
  SliverToBoxAdapter _buildHowItWorksSection(
      AppLocalizations l10n,
      bool isMobile,
      bool isTablet,
      ) {
    final steps = [
      {
        'step': '01',
        'title': l10n.landingStep1Title,
        'description': l10n.landingStep1Description,
        'icon': Icons.search_rounded,
      },
      {
        'step': '02',
        'title': l10n.landingStep2Title,
        'description': l10n.landingStep2Description,
        'icon': Icons.person_add_rounded,
      },
      {
        'step': '03',
        'title': l10n.landingStep3Title,
        'description': l10n.landingStep3Description,
        'icon': Icons.cloud_upload_rounded,
      },
      {
        'step': '04',
        'title': l10n.landingStep4Title,
        'description': l10n.landingStep4Description,
        'icon': Icons.lock_open_rounded,
      },
    ];

    return SliverToBoxAdapter(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 20 : (isTablet ? 40 : 60),
          vertical: isMobile ? 60 : 80,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.surface, AppColors.background],
          ),
        ),
        child: Column(
          children: [
            Text(
              l10n.landingHowItWorksTitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                fontSize: isMobile ? 28 : (isTablet ? 36 : 42),
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: isMobile ? 12 : 16),
            Text(
              l10n.landingHowItWorksSubtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: isMobile ? 14 : (isTablet ? 16 : 18),
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: isMobile ? 40 : 60),

            ...steps.asMap().entries.map((entry) {
              final index = entry.key;
              final step = entry.value;
              return _buildStepCard(
                step,
                index,
                steps.length,
                isMobile,
                isTablet,
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildStepCard(
      Map<String, dynamic> step,
      int index,
      int total,
      bool isMobile,
      bool isTablet,
      ) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: isMobile ? 12 : 16),
      padding: EdgeInsets.all(isMobile ? 20 : 24),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
        border: Border.all(color: AppColors.borderMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: isMobile
          ? Column(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              gradient: AppColors.accentGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.accent.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                step['step'] as String,
                style: GoogleFonts.manrope(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          SizedBox(height: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                step['title'] as String,
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 8),
              Text(
                step['description'] as String,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Icon(
            step['icon'] as IconData,
            color: AppColors.accent,
            size: 32,
          ),
        ],
      )
          : Row(
        children: [
          Container(
            width: isTablet ? 70 : 80,
            height: isTablet ? 70 : 80,
            decoration: BoxDecoration(
              gradient: AppColors.accentGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.accent.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                step['step'] as String,
                style: GoogleFonts.manrope(
                  color: Colors.white,
                  fontSize: isTablet ? 22 : 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          SizedBox(width: isTablet ? 20 : 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step['title'] as String,
                  style: GoogleFonts.manrope(
                    fontSize: isTablet ? 20 : 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  step['description'] as String,
                  style: GoogleFonts.inter(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 16),
          Icon(
            step['icon'] as IconData,
            color: AppColors.accent,
            size: isTablet ? 32 : 36,
          ),
        ],
      ),
    );
  }

  // ==================== CTA SECTION ====================
  SliverToBoxAdapter _buildCtaSection(
      BuildContext context,
      AppLocalizations l10n,
      bool isMobile,
      bool isTablet,
      ) {
    return SliverToBoxAdapter(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 20 : (isTablet ? 40 : 60),
          vertical: isMobile ? 60 : 80,
        ),
        decoration: BoxDecoration(gradient: AppColors.premiumGradient),
        child: Column(
          children: [
            Text(
              l10n.landingCtaTitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                fontSize: isMobile ? 32 : (isTablet ? 40 : 48),
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            SizedBox(height: isMobile ? 12 : 16),
            Container(
              constraints: BoxConstraints(maxWidth: 700),
              child: Text(
                l10n.landingCtaDescription,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: isMobile ? 15 : (isTablet ? 16 : 18),
                  color: Colors.white70,
                  height: 1.5,
                ),
              ),
            ),
            SizedBox(height: isMobile ? 32 : 40),
            ElevatedButton(
              onPressed: () {
                context.go('/all-lockers');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.accent,
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 32 : 48,
                  vertical: isMobile ? 18 : 20,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
                ),
                elevation: 8,
              ),
              child: Text(
                l10n.landingCtaButton,
                style: GoogleFonts.inter(
                  fontSize: isMobile ? 16 : 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== FOOTER SECTION ====================
  SliverToBoxAdapter _buildFooterSection(AppLocalizations l10n, bool isMobile) {
    return SliverToBoxAdapter(
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: isMobile ? 32 : 40,
          horizontal: isMobile ? 20 : 24,
        ),
        color: AppColors.primaryDark,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppColors.premiumGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.cloud,
                    color: Colors.white,
                    size: isMobile ? 20 : 24,
                  ),
                ),
                SizedBox(width: isMobile ? 8 : 12),
                Text(
                  'SkyBox',
                  style: GoogleFonts.manrope(
                    fontSize: isMobile ? 20 : 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            SizedBox(height: isMobile ? 12 : 20),
            Text(
              l10n.landingFooterTagline,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: Colors.white70,
                fontSize: isMobile ? 14 : 16,
              ),
            ),
            SizedBox(height: isMobile ? 20 : 30),
            Text(
              l10n.landingFooterCopyright,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: Colors.white54,
                fontSize: isMobile ? 11 : 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HeroSectionBuilder {
  static SliverToBoxAdapter build(
      BuildContext context,
      AppLocalizations l10n,
      bool isMobile,
      bool isTablet,
      ScrollController scrollController,
      ) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isDesktop = !isMobile && !isTablet;

    return SliverToBoxAdapter(
      child: Container(
        height: isMobile ? screenHeight * 0.95 : screenHeight,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF0F172A)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Orqa fon elementlari
            if (!isMobile) ...[
              Positioned(
                right: -150,
                top: -150,
                child: Container(
                  width: 600,
                  height: 600,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Color(0xFF3B82F6).withOpacity(0.1),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: -100,
                bottom: -100,
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Color(0xFF10B981).withOpacity(0.08),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ],

            // Suzuvchi elementlar
            if (!isMobile) ...[
              Positioned(
                left: 100,
                top: 200,
                child: _FloatingCloud(size: 40),
              ),
              Positioned(
                right: 150,
                bottom: 300,
                child: _FloatingCloud(size: 60),
              ),
              Positioned(
                left: 200,
                bottom: 150,
                child: _FloatingCloud(size: 30),
              ),
              Positioned(
                right: 300,
                top: 80,
                child: _FloatingCloud(size: 25),
              ),
              Positioned(
                left: 50,
                top: 350,
                child: _FloatingCloud(size: 45),
              ),
              Positioned(
                right: 80,
                bottom: 100,
                child: _FloatingCloud(size: 35),
              ),
              Positioned(
                left: 300,
                top: 450,
                child: _FloatingCloud(size: 50),
              ),
              Positioned(
                left: 400,
                top: 150,
                child: _FloatingCloud(size: 20),
              ),
              Positioned(
                right: 400,
                bottom: 250,
                child: _FloatingCloud(size: 25),
              ),
              Positioned(
                left: 150,
                top: 500,
                child: _FloatingCloud(size: 18),
              ),
            ] else ...[
              Positioned(
                left: 20,
                top: 100,
                child: _FloatingCloud(size: 30),
              ),
              Positioned(
                right: 30,
                bottom: 200,
                child: _FloatingCloud(size: 40),
              ),
              Positioned(
                left: 40,
                bottom: 100,
                child: _FloatingCloud(size: 25),
              ),
              Positioned(
                right: 50,
                top: 250,
                child: _FloatingCloud(size: 35),
              ),
              Positioned(
                left: 100,
                top: 350,
                child: _FloatingCloud(size: 20),
              ),
            ],

            // Nozik chiziqlar
            if (!isMobile) ...[
              Positioned(
                left: 0,
                right: 0,
                top: 100,
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Color(0xFF3B82F6).withOpacity(0.1),
                        Color(0xFF3B82F6).withOpacity(0.2),
                        Color(0xFF3B82F6).withOpacity(0.1),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 100,
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Color(0xFF10B981).withOpacity(0.1),
                        Color(0xFF10B981).withOpacity(0.2),
                        Color(0xFF10B981).withOpacity(0.1),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ],

            // Asosiy kontent
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  physics: NeverScrollableScrollPhysics(),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 20 : (isTablet ? 40 : 60),
                      vertical: isMobile ? 24 : 40,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(height: isMobile ? 40 : 60),

                        // Badge
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 12 : 16,
                            vertical: isMobile ? 6 : 8,
                          ),
                          decoration: BoxDecoration(
                            color: Color(0xFF3B82F6).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Color(0xFF3B82F6).withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_rounded,
                                color: Color(0xFF10B981),
                                size: isMobile ? 14 : 16,
                              ),
                              SizedBox(width: 6),
                              Text(
                                l10n.landingHeroBadge,
                                style: GoogleFonts.inter(
                                  fontSize: isMobile ? 10 : 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF60A5FA),
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: isMobile ? 24 : (isTablet ? 32 : 48)),

                        // Asosiy sarlavha
                        ShaderMask(
                          shaderCallback: (bounds) {
                            return LinearGradient(
                              colors: [
                                Color(0xFF3B82F6),
                                Color(0xFF60A5FA),
                                Color(0xFF93C5FD),
                              ],
                              stops: [0.0, 0.5, 1.0],
                            ).createShader(bounds);
                          },
                          child: Text(
                            l10n.landingHeroTitle,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.manrope(
                              fontSize: isMobile ? 32 : (isTablet ? 48 : 64),
                              fontWeight: FontWeight.w800,
                              height: 1.1,
                              letterSpacing: -1,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        SizedBox(height: isMobile ? 25 : 46),

                        // Tavsif
                        Container(
                          constraints: BoxConstraints(
                            maxWidth: double.infinity,
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 0 : 20,
                          ),
                          child: Text(
                            l10n.landingHeroDescription,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: isMobile ? 14 : (isTablet ? 17 : 20),
                              color: Color(0xFFCBD5E1),
                              height: 1.6,
                              fontWeight: FontWeight.w400,
                              letterSpacing: 0.1,
                            ),
                          ),
                        ),

                        SizedBox(height: isMobile ? 32 : (isTablet ? 40 : 56)),

                        // Integratsiyalar
                        Container(
                          constraints: BoxConstraints(
                            maxWidth: double.infinity,
                          ),
                          child: _InfiniteIntegrationsScroll(
                            l10n: l10n,
                            isMobile: isMobile,
                          ),
                        ),

                        SizedBox(height: isMobile ? 32 : (isTablet ? 40 : 56)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Cheksiz aylanuvchi integratsiya platformalari widgeti
class _InfiniteIntegrationsScroll extends StatefulWidget {
  final AppLocalizations l10n;
  final bool isMobile;

  const _InfiniteIntegrationsScroll({
    required this.l10n,
    required this.isMobile,
  });

  @override
  State<_InfiniteIntegrationsScroll> createState() =>
      _InfiniteIntegrationsScrollState();
}

class _InfiniteIntegrationsScrollState
    extends State<_InfiniteIntegrationsScroll> {
  late ScrollController _scrollController;
  late Timer _timer;
  double _scrollOffset = 0;
  final double _scrollSpeed = 30.0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    _timer = Timer.periodic(Duration(milliseconds: 16), (timer) {
      if (_scrollController.hasClients) {
        _scrollOffset += _scrollSpeed / 60;

        final maxScroll = _scrollController.position.maxScrollExtent;
        if (_scrollOffset >= maxScroll / 2) {
          _scrollOffset = 0;
        }

        _scrollController.jumpTo(_scrollOffset);
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final integrations = _getIntegrations();

    return MouseRegion(
      onEnter: (_) => _timer.cancel(),
      onExit: (_) {
        _timer = Timer.periodic(Duration(milliseconds: 16), (timer) {
          if (_scrollController.hasClients) {
            _scrollOffset += _scrollSpeed / 60;
            final maxScroll = _scrollController.position.maxScrollExtent;
            if (_scrollOffset >= maxScroll / 2) {
              _scrollOffset = 0;
            }
            _scrollController.jumpTo(_scrollOffset);
          }
        });
      },
      child: SizedBox(
        height: 200,
        child: ListView.builder(
          controller: _scrollController,
          scrollDirection: Axis.horizontal,
          physics: ClampingScrollPhysics(),
          itemCount: null,
          itemBuilder: (context, index) {
            final integration = integrations[index % integrations.length];
            return Padding(
              padding: EdgeInsets.only(left: index == 0 ? 0 : 12, right: 12),
              child: _IntegrationCard(
                logoUrl: integration['logoUrl'],
                icon: integration['icon'],
                title: integration['title']!,
                description: integration['description']!,
                color: integration['color']!,
                gradient: integration['gradient']!,
                isMobile: widget.isMobile,
              ),
            );
          },
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getIntegrations() {
    return [
      {
        'logoUrl':
        'https://upload.wikimedia.org/wikipedia/commons/thumb/8/82/Telegram_logo.svg/2048px-Telegram_logo.svg.png',
        'title': 'Telegram',
        'description': widget.l10n.landingIntegrationTelegramDesc,
        'color': const Color(0xFF0088cc),
        'gradient': LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF0088cc), const Color(0xFF00a0e9)],
        ),
      },
      {
        'logoUrl':
        'https://upload.wikimedia.org/wikipedia/commons/a/a5/Instagram_icon.png',
        'title': 'Instagram',
        'description': widget.l10n.landingIntegrationInstagramDesc,
        'color': const Color(0xFFE1306C),
        'gradient': LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF405DE6),
            const Color(0xFF5851DB),
            const Color(0xFF833AB4),
            const Color(0xFFC13584),
            const Color(0xFFE1306C),
            const Color(0xFFFD1D1D),
          ],
        ),
      },
      {
        'logoUrl':
        'https://cdn.iconscout.com/icon/free/png-256/free-gmail-logo-icon-svg-download-png-2476484.png?f=webp',
        'title': 'Gmail',
        'description': widget.l10n.landingIntegrationGmailDesc,
        'color': const Color(0xFFEA4335),
        'gradient': LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFFEA4335), const Color(0xFFC5221F)],
        ),
      },
      {
        'logoUrl':
        'https://cdn-icons-png.freepik.com/256/8050/8050830.png?semt=ais_white_label',
        'title': 'iCloud',
        'description': widget.l10n.landingIntegrationICloudDesc,
        'color': const Color(0xFF007AFF),
        'gradient': LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF007AFF), const Color(0xFF0051D5)],
        ),
      },
      {
        'logoUrl':
        'https://upload.wikimedia.org/wikipedia/commons/4/45/Notion_app_logo.png',
        'title': 'Notion',
        'description': widget.l10n.landingIntegrationNotionDesc,
        'color': const Color(0xFF000000),
        'gradient': LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF000000), const Color(0xFF2E2E2E)],
        ),
      },
      {
        'logoUrl':
        'https://upload.wikimedia.org/wikipedia/commons/thumb/1/12/Google_Drive_icon_%282020%29.svg/2295px-Google_Drive_icon_%282020%29.svg.png',
        'title': 'Google Drive',
        'description': widget.l10n.landingIntegrationGoogleDriveDesc,
        'color': const Color(0xFF4285F4),
        'gradient': LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, const Color(0xFF4285F4).withOpacity(0.15)],
        ),
      },
      {
        'logoUrl':
        'https://upload.wikimedia.org/wikipedia/commons/thumb/7/78/Dropbox_Icon.svg/2202px-Dropbox_Icon.svg.png',
        'title': 'Dropbox',
        'description': widget.l10n.landingIntegrationDropboxDesc,
        'color': const Color(0xFF0061FF),
        'gradient': LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF0061FF), const Color(0xFF00C2FF)],
        ),
      },
      {
        'logoUrl':
        'https://upload.wikimedia.org/wikipedia/commons/thumb/6/6b/WhatsApp.svg/2048px-WhatsApp.svg.png',
        'title': 'WhatsApp',
        'description': widget.l10n.landingIntegrationWhatsAppDesc,
        'color': const Color(0xFF25D366),
        'gradient': LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF25D366), const Color(0xFF128C7E)],
        ),
      },
      {
        'logoUrl': 'https://pbs.twimg.com/media/D671gzCVUAITUua.png',
        'title': 'OneDrive',
        'description': widget.l10n.landingIntegrationOneDriveDesc,
        'color': const Color(0xFF0078D4),
        'gradient': LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF0078D4), const Color(0xFF005A9E)],
        ),
      },
      {
        'logoUrl':
        'https://upload.wikimedia.org/wikipedia/commons/thumb/d/d5/Slack_icon_2019.svg/1200px-Slack_icon_2019.svg.png',
        'title': 'Slack',
        'description': widget.l10n.landingIntegrationSlackDesc,
        'color': const Color(0xFF4A154B),
        'gradient': LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF4A154B), const Color(0xFF611F69)],
        ),
      },
    ];
  }
}

class _IntegrationCard extends StatefulWidget {
  final String? logoUrl;
  final IconData? icon;
  final String title;
  final String description;
  final Color color;
  final Gradient gradient;
  final bool isMobile;

  const _IntegrationCard({
    this.logoUrl,
    this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.gradient,
    required this.isMobile,
  });

  @override
  State<_IntegrationCard> createState() => _IntegrationCardState();
}

class _IntegrationCardState extends State<_IntegrationCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final double cardWidth = widget.isMobile ? 160 : 200;
    final double logoSize = widget.isMobile ? 48 : 56;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 250),
        width: cardWidth,
        decoration: BoxDecoration(
          color: Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isHovered
                ? widget.color.withOpacity(0.3)
                : Color(0xFF334155),
            width: _isHovered ? 3 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovered
                  ? widget.color.withOpacity(0.15)
                  : Colors.black.withOpacity(0.1),
              blurRadius: _isHovered ? 20 : 8,
              offset: Offset(0, _isHovered ? 8 : 2),
            ),
          ],
        ),
        child: AnimatedScale(
          duration: Duration(milliseconds: 250),
          scale: _isHovered ? 1.05 : 1.0,
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.all(widget.isMobile ? 16 : 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.logoUrl != null)
                      AnimatedContainer(
                        duration: Duration(milliseconds: 250),
                        width: logoSize,
                        height: logoSize,
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              widget.color.withOpacity(0.08),
                              widget.color.withOpacity(0.12),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: widget.color.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: Image.network(
                          widget.logoUrl!,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              widget.icon ?? Icons.apps_rounded,
                              color: widget.color,
                              size: logoSize * 0.5,
                            );
                          },
                        ),
                      )
                    else
                      AnimatedContainer(
                        duration: Duration(milliseconds: 250),
                        width: logoSize,
                        height: logoSize,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF94A3B8).withOpacity(0.05),
                              Color(0xFF94A3B8).withOpacity(0.1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Color(0xFF94A3B8).withOpacity(0.15),
                            width: 1,
                          ),
                        ),
                        child: Icon(
                          widget.icon ?? Icons.apps_rounded,
                          color: Color(0xFF94A3B8).withOpacity(0.5),
                          size: logoSize * 0.5,
                        ),
                      ),
                    SizedBox(height: widget.isMobile ? 12 : 16),
                    Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: widget.isMobile ? 15 : 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      widget.description,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: widget.isMobile ? 11 : 12,
                        color: Color(0xFF94A3B8),
                        height: 1.4,
                        letterSpacing: -0.1,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Hover indicator
              if (_isHovered)
                Positioned(
                  bottom: 10,
                  right: 10,
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 200),
                    padding: EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [widget.color.withOpacity(0.9), widget.color],
                      ),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: widget.color.withOpacity(0.3),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FloatingCloud extends StatelessWidget {
  final double size;
  final Color color;

  const _FloatingCloud({
    required this.size,
    this.color = const Color(0xFF93C5FD),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withOpacity(0.4),
            color.withOpacity(0.1),
            Colors.transparent,
          ],
        ),
      ),
      child: Icon(Icons.cloud, size: size * 0.8, color: color.withOpacity(0.8)),
    );
  }
}