import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:skybox/l10n/app_localizations.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:universal_html/html.dart' as html;
import '../cubits/locker_cubit.dart';
import '../cubits/files_cubit.dart';
import '../services/file_download_service.dart';
import '../services/share_service.dart';
import '../services/web_file_upload_service.dart';
import '../utils/app_colors.dart';
import '../services/file_upload_service.dart';
import '../services/supabase_api_service.dart';
import '../models/file_model.dart';
import 'ai_chat_page.dart';
import 'chat_page.dart';
import 'components/locker_storage_bar.dart';
import 'components/locker_filter_chips.dart';
import 'components/locker_file_grid.dart';
import 'components/locker_upload_options.dart';
import 'components/locker_file_options.dart';

class LockerPage extends StatefulWidget {
  final String lockerId;

  const LockerPage({Key? key, required this.lockerId}) : super(key: key);

  @override
  State<LockerPage> createState() => _LockerPageState();
}

class _LockerPageState extends State<LockerPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedView = 'line';
  String _selectedFilter = 'all';
  final ScrollController _scrollController = ScrollController();
  final FileUploadService _fileUploadService = FileUploadService();

  final SupabaseApiService _apiService = SupabaseApiService(
    Supabase.instance.client,
  );

  bool _isUploading = false;
  bool _isOpeningFile = false;
  double _uploadProgress = 0.0;
  String _uploadingFileName = '';
  int _currentFileIndex = 0;
  int _totalFiles = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<LockerCubit>().loadLocker(widget.lockerId);
    context.read<FilesCubit>().loadFiles(
      widget.lockerId,
    ); // Browser back/forward ni bloklaydi
    html.window.onPopState.listen((event) {
      html.window.history.pushState(null, '', html.window.location.href);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Column(
            children: [
              _buildAppBar(isMobile),
              _buildTabBar(isMobile),
              Expanded(
                child: TabBarView(
                  controller: _tabController,

                  children: [
                    _buildFilesTab(isMobile),
                    buildIntegrationsTab(isMobile),
                  ],
                ),
              ),
            ],
          ),
          if (_isUploading) _buildUploadingOverlay(),
        ],
      ),
      floatingActionButton: _tabController.index == 0 && !_isUploading
          ? _buildFAB(isMobile)
          : null,
    );
  }

  Widget _buildAppBar(bool isMobile) {
    final loc = AppLocalizations.of(context)!;
    return Container(
      color: AppColors.surface,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 8 : 16,
            vertical: 8,
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => context.go('/'),
              ),
              const SizedBox(width: 8),
              BlocBuilder<LockerCubit, LockerState>(
                builder: (context, state) {
                  if (state is LockerLoaded) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: state.locker.isPremium
                            ? AppColors.gold.withOpacity(0.15)
                            : AppColors.accent.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        state.locker.number,
                        style: TextStyle(
                          fontSize: isMobile ? 14 : 16,
                          fontWeight: FontWeight.w900,
                          color: state.locker.isPremium
                              ? AppColors.gold
                              : AppColors.accent,
                        ),
                      ),
                    );
                  }
                  return Text(loc.lockerPageTitle);
                },
              ),
              const Spacer(),

              BlocBuilder<LockerCubit, LockerState>(
                builder: (context, state) {
                  if (state is LockerLoaded) {
                    return IconButton(
                      icon: Icon(
                        CupertinoIcons.chat_bubble_text,
                        color: AppColors.textPrimary,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ChatPage(lockerNumber: state.locker.number),
                          ),
                        );
                      },
                    );
                  }
                  return const SizedBox();
                },
              ),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar(bool isMobile) {
    return Container(
      color: AppColors.surface,
      child: TabBar(
        controller: _tabController,
        indicatorColor: AppColors.accent,
        indicatorWeight: 3,
        dividerColor: Colors.transparent,
        labelColor: AppColors.accent,
        unselectedLabelColor: AppColors.textMuted,
        labelStyle: TextStyle(
          fontSize: isMobile ? 15 : 16,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: isMobile ? 15 : 16,
          fontWeight: FontWeight.w600,
        ),
        tabs: const [
          Tab(text: 'Fayllar'),
          Tab(text: 'Integratsiyalar'),
        ],
      ),
    );
  }

  Widget _buildFilesTab(bool isMobile) {
    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        _buildStorageBarSliver(isMobile),
        _buildSliverPersistentHeader(),
        _buildSliverContent(isMobile),
      ],
    );
  }

  Widget buildIntegrationsTab(bool isMobile) {
    final screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount = 2;

    if (screenWidth > 1400) {
      crossAxisCount = 6;
    } else if (screenWidth > 1100) {
      crossAxisCount = 5;
    } else if (screenWidth > 900) {
      crossAxisCount = 4;
    } else if (screenWidth > 600) {
      crossAxisCount = 3;
    }

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 16 : 24,
            vertical: isMobile ? 16 : 24,
          ),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              childAspectRatio: 0.85,
              crossAxisSpacing: isMobile ? 12 : 16,
              mainAxisSpacing: isMobile ? 12 : 16,
            ),
            delegate: SliverChildListDelegate([
              _buildIntegrationCard(
                logoUrl:
                    'https://upload.wikimedia.org/wikipedia/commons/thumb/8/82/Telegram_logo.svg/2048px-Telegram_logo.svg.png',
                title: 'Telegram',
                description:
                    'Barcha guruh va shaxsiy chatlaringizdagi medialarni ko\'ring',
                color: const Color(0xFF0088cc),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [const Color(0xFF0088cc), const Color(0xFF00a0e9)],
                ),
                isMobile: isMobile,
              ),
              _buildIntegrationCard(
                logoUrl:
                    'https://upload.wikimedia.org/wikipedia/commons/a/a5/Instagram_icon.png',
                title: 'Instagram',
                description:
                    'Post, story va reels videolaringizni bir joyda saqlang',
                color: const Color(0xFFE1306C),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF405DE6), // Instagram blue
                    const Color(0xFF5851DB),
                    const Color(0xFF833AB4), // Instagram purple
                    const Color(0xFFC13584), // Instagram magenta
                    const Color(0xFFE1306C), // Instagram pink-red
                    const Color(0xFFFD1D1D), // Instagram red
                  ],
                ),
                isMobile: isMobile,
              ),
              _buildIntegrationCard(
                logoUrl:
                    'https://cdn.iconscout.com/icon/free/png-256/free-gmail-logo-icon-svg-download-png-2476484.png?f=webp',
                title: 'Gmail',
                description:
                    'Email ilovalaringizdagi rasmlar va fayllarni oson topib oling',
                color: const Color(0xFFEA4335),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [const Color(0xFFEA4335), const Color(0xFFC5221F)],
                ),
                isMobile: isMobile,
              ),
              _buildIntegrationCard(
                logoUrl:
                    'https://cdn-icons-png.freepik.com/256/8050/8050830.png?semt=ais_white_label',
                title: 'iCloud',
                description:
                    'Apple qurilmalaringizdagi barcha fotosuratlaringiz',
                color: const Color(0xFF007AFF),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [const Color(0xFF007AFF), const Color(0xFF0051D5)],
                ),
                isMobile: isMobile,
              ),
              _buildIntegrationCard(
                logoUrl:
                    'https://upload.wikimedia.org/wikipedia/commons/4/45/Notion_app_logo.png',
                title: 'Notion',
                description:
                    'Notion sahifalaringizdagi media va fayllarni sinxronlang',
                color: const Color(0xFF000000),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [const Color(0xFF000000), const Color(0xFF2E2E2E)],
                ),
                isMobile: isMobile,
              ), // Google Drive - eng muhimi!
              _buildIntegrationCard(
                logoUrl:
                    'https://upload.wikimedia.org/wikipedia/commons/thumb/1/12/Google_Drive_icon_%282020%29.svg/2295px-Google_Drive_icon_%282020%29.svg.png',
                title: 'Google Drive',
                description:
                    'Google Drive\'dagi barcha fayllaringizni SkyBox bilan sinxronlang',
                color: const Color(0xFF4285F4),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white,
                    const Color(0xFF4285F4).withOpacity(0.15),
                  ],
                ),
                isMobile: isMobile,
              ),

              // Dropbox
              _buildIntegrationCard(
                logoUrl:
                    'https://upload.wikimedia.org/wikipedia/commons/thumb/7/78/Dropbox_Icon.svg/2202px-Dropbox_Icon.svg.png',
                title: 'Dropbox',
                description:
                    'Dropbox fayllaringizni SkyBox\'ga avtomatik yuklang',
                color: const Color(0xFF0061FF),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [const Color(0xFF0061FF), const Color(0xFF00C2FF)],
                ),
                isMobile: isMobile,
              ),

              // WhatsApp
              _buildIntegrationCard(
                logoUrl:
                    'https://upload.wikimedia.org/wikipedia/commons/thumb/6/6b/WhatsApp.svg/2048px-WhatsApp.svg.png',
                title: 'WhatsApp',
                description:
                    'WhatsApp chatlaridagi rasmlar, videolar va hujjatlarni saqlang',
                color: const Color(0xFF25D366),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [const Color(0xFF25D366), const Color(0xFF128C7E)],
                ),
                isMobile: isMobile,
              ),

              // Microsoft OneDrive
              _buildIntegrationCard(
                logoUrl: 'https://pbs.twimg.com/media/D671gzCVUAITUua.png',
                title: 'OneDrive',
                description:
                    'Microsoft 365 va OneDrive\'dagi fayllaringizni boshqaring',
                color: const Color(0xFF0078D4),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [const Color(0xFF0078D4), const Color(0xFF005A9E)],
                ),
                isMobile: isMobile,
              ),

              // Slack
              _buildIntegrationCard(
                logoUrl:
                    'https://upload.wikimedia.org/wikipedia/commons/thumb/d/d5/Slack_icon_2019.svg/1200px-Slack_icon_2019.svg.png',
                title: 'Slack',
                description:
                    'Slack kanallaridagi fayllar va media kontentni eksport qiling',
                color: const Color(0xFF4A154B),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [const Color(0xFF4A154B), const Color(0xFF611F69)],
                ),
                isMobile: isMobile,
              ),
              _buildIntegrationCard(
                logoUrl: null,
                icon: Icons.add_rounded,
                title: 'Ko\'proq',
                description: 'Tez orada yana ko\'plab xizmatlar qo\'shiladi',
                color: AppColors.textMuted.withOpacity(0.3),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.textMuted.withOpacity(0.1),
                    AppColors.textMuted.withOpacity(0.3),
                  ],
                ),
                isMobile: isMobile,
                isComingSoon: true,
              ),
            ]),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildIntegrationCard({
    String? logoUrl,
    IconData? icon,
    required String title,
    required String description,
    required Color color,
    required Gradient gradient,
    required bool isMobile,
    bool isComingSoon = false,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final double logoSize = screenWidth > 1200
        ? 64
        : screenWidth > 800
        ? 60
        : screenWidth > 600
        ? 56
        : 52;

    bool isHovered = false;

    return StatefulBuilder(
      builder: (context, setState) {
        return MouseRegion(
          onEnter: (_) => setState(() => isHovered = true),
          onExit: (_) => setState(() => isHovered = false),
          cursor: isComingSoon
              ? SystemMouseCursors.forbidden
              : SystemMouseCursors.click,
          child: GestureDetector(
            onTap: isComingSoon
                ? null
                : () => _showIntegrationComingSoon(title),
            child: AnimatedContainer(
              duration: Duration(milliseconds: 250),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isHovered && !isComingSoon
                      ? color.withOpacity(0.3)
                      : AppColors.borderLight,
                  width: isHovered && !isComingSoon ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isHovered && !isComingSoon
                        ? color.withOpacity(0.15)
                        : Colors.black.withOpacity(0.03),
                    blurRadius: isHovered && !isComingSoon ? 20 : 8,
                    offset: Offset(0, isHovered && !isComingSoon ? 8 : 2),
                  ),
                ],
              ),
              child: AnimatedScale(
                duration: Duration(milliseconds: 250),
                scale: isHovered && !isComingSoon ? 0.98 : 1.0,
                child: Stack(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(isMobile ? 20 : 24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (logoUrl != null)
                            AnimatedContainer(
                              duration: Duration(milliseconds: 250),
                              width: logoSize,
                              height: logoSize,
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    color.withOpacity(0.08),
                                    color.withOpacity(0.12),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: color.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                              child: Image.network(
                                logoUrl,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return Icon(
                                    icon ?? Icons.apps_rounded,
                                    color: color,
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
                                    AppColors.textMuted.withOpacity(0.05),
                                    AppColors.textMuted.withOpacity(0.1),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.textMuted.withOpacity(0.15),
                                  width: 1,
                                ),
                              ),
                              child: Icon(
                                icon ?? Icons.apps_rounded,
                                color: AppColors.textMuted.withOpacity(0.5),
                                size: logoSize * 0.5,
                              ),
                            ),
                          SizedBox(height: isMobile ? 16 : 20),
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isMobile ? 16 : 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.3,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            description,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isMobile ? 12 : 13,
                              color: AppColors.textMuted,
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
                    if (isHovered && !isComingSoon)
                      Positioned(
                        bottom: 12,
                        right: 12,
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 200),
                          padding: EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [color.withOpacity(0.9), color],
                            ),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: color.withOpacity(0.3),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),

                    if (isComingSoon) ...[
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.textMuted.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.textMuted.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            'Tez orada',
                            style: TextStyle(
                              fontSize: isMobile ? 10 : 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMuted,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showIntegrationComingSoon(String serviceName) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.celebration_rounded,
                  size: 48,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                '$serviceName integratsiyasi',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Tez orada $serviceName bilan integratsiya imkoniyati qo\'shiladi! Barcha medialaringizni bir joyda ko\'rishingiz va boshqarishingiz mumkin bo\'ladi.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.textMuted,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Tushundim',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStorageBarSliver(bool isMobile) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          isMobile ? 16 : 40,
          isMobile ? 16 : 20,
          isMobile ? 16 : 40,
          0,
        ),
        child: LockerStorageBar(lockerId: widget.lockerId, isMobile: isMobile),
      ),
    );
  }

  Widget _buildSliverPersistentHeader() {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return SliverPersistentHeader(
      pinned: true,
      delegate: _FilterHeaderDelegate(
        minHeight: isMobile ? 60 : 72,
        maxHeight: isMobile ? 60 : 72,
        child: Container(
          color: AppColors.background,
          child: LockerFilterChips(
            selectedFilter: _selectedFilter,
            selectedView: _selectedView,
            onFilterChanged: (filter) {
              setState(() => _selectedFilter = filter);
            },
            onViewChanged: (view) {
              setState(() => _selectedView = view);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSliverContent(bool isMobile) {
    return SliverToBoxAdapter(
      child: BlocBuilder<FilesCubit, FilesState>(
        builder: (context, state) {
          if (state is FilesLoading) {
            return SizedBox(
              height: MediaQuery.of(context).size.height * 0.5,
              child: const Center(child: CircularProgressIndicator()),
            );
          }

          if (state is FilesError) {
            return SizedBox(
              height: MediaQuery.of(context).size.height * 0.5,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: isMobile ? 64 : 80,
                      color: AppColors.error,
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? 40 : 100,
                      ),
                      child: Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: isMobile ? 14 : 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is FilesLoaded) {
            if (state.files.isEmpty) {
              return _buildEmptyState(isMobile);
            }

            final filteredFiles = _filterFiles(state.files);

            if (filteredFiles.isEmpty) {
              return SizedBox(
                height: MediaQuery.of(context).size.height * 0.5,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.folder_open_rounded,
                        size: isMobile ? 64 : 80,
                        color: AppColors.textMuted.withOpacity(0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppLocalizations.of(context)!.noFilesInCategory,
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: isMobile ? 14 : 16,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return LockerFileGrid(
              files: filteredFiles,
              viewType: _selectedView,
              isMobile: isMobile,
              onFileOpen: _openFile,
              onFileOptions: _showFileOptions,
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  List<FileModel> _filterFiles(List<FileModel> files) {
    if (_selectedFilter == 'all') return files;

    return files.where((file) {
      switch (_selectedFilter) {
        case 'images':
          return file.type == 'image';
        case 'documents':
          return file.type == 'document' || file.type == 'pdf';
        case 'videos':
          return file.type == 'video';
        case 'presentations':
          return file.type == 'presentation' ||
              file.type == 'ppt' ||
              file.type == 'pptx';
        case 'others':
          return !['image', 'document', 'pdf', 'video'].contains(file.type);
        default:
          return true;
      }
    }).toList();
  }

  Widget _buildEmptyState(bool isMobile) {
    final loc = AppLocalizations.of(context)!;
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.6,
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 40 : 100),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.cloud_upload_rounded,
                size: isMobile ? 80 : 120,
                color: AppColors.textMuted.withOpacity(0.5),
              ),
              const SizedBox(height: 24),
              Text(
                loc.noFiles,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: isMobile ? 24 : 28,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                loc.uploadFirstFile,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: isMobile ? 14 : 16,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () => _showUploadOptions(),
                icon: const Icon(Icons.add_rounded),
                label: Text(
                  loc.uploadFile,
                  style: TextStyle(
                    fontSize: isMobile ? 14 : 16,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 24 : 32,
                    vertical: isMobile ? 14 : 18,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUploadingOverlay() {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Card(
          margin: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 80,
                  height: 80,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 80,
                        height: 80,
                        child: CircularProgressIndicator(
                          value: _uploadProgress,
                          strokeWidth: 6,
                          backgroundColor: AppColors.borderLight,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.accent,
                          ),
                        ),
                      ),
                      Text(
                        '${(_uploadProgress * 100).toInt()}%',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  AppLocalizations.of(context)!.uploading,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (_uploadingFileName.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    _uploadingFileName,
                    style: TextStyle(fontSize: 14, color: AppColors.textMuted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ],
                if (_totalFiles > 1) ...[
                  const SizedBox(height: 8),
                  Text(
                    '$_currentFileIndex / $_totalFiles',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent,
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

  Widget _buildFAB(bool isMobile) {
    final loc = AppLocalizations.of(context)!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // AI Chat Button
        FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => BlocProvider.value(
                  value: context.read<FilesCubit>(),
                  child: AIChatPageSTT(
                    lockerId: widget.lockerId,
                    lockerNumber: context.read<LockerCubit>().state is LockerLoaded
                        ? (context.read<LockerCubit>().state as LockerLoaded).locker.number
                        : 'Locker',
                  ),
                ),
              ),
            );
          },
          backgroundColor: AppColors.accent,
          heroTag: 'ai_chat',
          child: Icon(Icons.auto_awesome, color: Colors.white),
        ),
        SizedBox(width: 16),
        // Upload Button
        FloatingActionButton.extended(
          onPressed: (_isUploading || _isOpeningFile) ? null : _showUploadOptions,
          backgroundColor: (_isUploading || _isOpeningFile)
              ? AppColors.textMuted
              : AppColors.accent,
          heroTag: 'upload',
          icon: const Icon(Icons.add_rounded, color: Colors.white),
          label: Text(
            _isUploading
                ? loc.uploading
                : _isOpeningFile
                ? loc.opening
                : loc.uploadFile,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: isMobile ? 14 : 16,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  void _showUploadOptions() {
    showLockerUploadOptions(
      context: context,
      onGalleryUpload: _handleGalleryUpload,
      onCameraUpload: _showCameraOptions,
      onFileUpload: _handleFileUpload,
    );
  }

  Future<void> _showCameraOptions() async {
    // Camera options implementation
  }

  Future<void> _handleFileUpload() async {
    if (_isUploading) return;

    try {
      setState(() {
        _isUploading = true;
        _uploadProgress = 0.0;
        _totalFiles = 0;
        _currentFileIndex = 0;
      });

      List<FileModel>? files;

      if (kIsWeb) {
        final webService = WebFileUploadService();
        files = await webService.pickFiles(
          lockerId: widget.lockerId,
          allowMultiple: true,
        );
      } else {
        files = await _fileUploadService.pickFiles(
          lockerId: widget.lockerId,
          allowMultiple: true,
        );
      }

      if (files != null && files.isNotEmpty) {
        setState(() => _totalFiles = files!.length);

        for (int i = 0; i < files.length; i++) {
          setState(() {
            _currentFileIndex = i + 1;
            _uploadingFileName = files![i].name;
            _uploadProgress = (i + 1) / files.length;
          });

          context.read<FilesCubit>().addFile(files[i]);
          await Future.delayed(const Duration(milliseconds: 300));
        }

        await context.read<LockerCubit>().loadLocker(widget.lockerId);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context)!.filesUploaded(files.length),
              ),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.error(e)),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _uploadProgress = 0.0;
          _uploadingFileName = '';
          _totalFiles = 0;
          _currentFileIndex = 0;
        });
      }
    }
  }

  // lib/pages/locker_page.dart - KEY UPDATES

  // ============================================
  // Replace _openFile method with this:
  // ============================================
  // lib/pages/locker_page.dart - KEY UPDATES

  // ============================================
  // Replace _openFile method with this:
  // ============================================
  Future<void> _openFile(FileModel file) async {
    context.read<FilesCubit>().openFile(file);
  }

  void _showFileOptions(FileModel file) {
    showLockerFileOptions(
      context: context,
      file: file,
      onOpen: () => _openFile(file),
      onDownload: () {
        // Download (cache) file without opening
        if (!file.isLocallyAvailable) {
          context.read<FilesCubit>().openFile(file);
        }
      },
      onShare: () => shareFileSecure(
        context: context,
        apiService: _apiService,
        file: file,
      ),
      onDelete: () => _confirmDelete(file),
    );
  }

  void _confirmDelete(FileModel file) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(
              Icons.delete_outline_rounded,
              color: AppColors.error,
              size: 24,
            ),
            SizedBox(width: 12),
            Text('Faylni o\'chirish'),
          ],
        ),
        content: Text(
          '${file.name} faylini o\'chirishni xohlaysizmi? Bu amalni qaytarib bo\'lmaydi.',
          style: TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Bekor qilish'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: Text('O\'chirish'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      // Cubit will handle the delete with progress
      context.read<FilesCubit>().deleteFile(file.id);
    }
  }

  // ============================================
  // Update _handleGalleryUpload method:
  // ============================================

  Future<void> _handleGalleryUpload() async {
    if (_isUploading) return;

    try {
      setState(() {
        _isUploading = true;
        _uploadProgress = 0.0;
        _totalFiles = 0;
        _currentFileIndex = 0;
      });

      final files = await _fileUploadService.pickFromGallery(
        lockerId: widget.lockerId,
        allowMultiple: true,
      );

      if (files != null && files.isNotEmpty) {
        setState(() => _totalFiles = files.length);

        for (int i = 0; i < files.length; i++) {
          setState(() {
            _currentFileIndex = i + 1;
            _uploadingFileName = files[i].name;
          });

          // Add file to cubit - it will show progress
          await context.read<FilesCubit>().uploadFileWithProgress(
            file: files[i],
            uploadFunction: (onProgress) async {
              // This would be called during actual upload
              // For now, simulate progress
              for (double p = 0.0; p <= 1.0; p += 0.1) {
                onProgress(p);
                setState(() => _uploadProgress = p);
                await Future.delayed(const Duration(milliseconds: 100));
              }
              return files[i];
            },
          );
        }

        await context.read<LockerCubit>().loadLocker(widget.lockerId);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context)!.filesUploaded(files.length),
              ),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.error(e)),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _uploadProgress = 0.0;
          _uploadingFileName = '';
          _totalFiles = 0;
          _currentFileIndex = 0;
        });
      }
    }
  }
}

class _FilterHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double minHeight;
  final double maxHeight;
  final Widget child;

  _FilterHeaderDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(context, double shrinkOffset, bool overlapsContent) {
    return Container(color: AppColors.background, child: child);
  }

  @override
  bool shouldRebuild(_FilterHeaderDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}
