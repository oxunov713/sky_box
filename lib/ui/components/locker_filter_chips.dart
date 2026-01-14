import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

class LockerFilterChips extends StatelessWidget {
  final String selectedFilter;
  final String selectedView;
  final Function(String) onFilterChanged;
  final Function(String) onViewChanged;

  const LockerFilterChips({
    Key? key,
    required this.selectedFilter,
    required this.selectedView,
    required this.onFilterChanged,
    required this.onViewChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    final filters = [
      {'id': 'all', 'label': 'Barchasi', 'icon': Icons.folder_rounded},
      {'id': 'images', 'label': 'Rasmlar', 'icon': Icons.image_rounded},
      {
        'id': 'documents',
        'label': 'Hujjatlar',
        'icon': Icons.description_rounded,
      },
      {
        'id': 'presentations',
        'label': 'Taqdimotlar',
        'icon': Icons.slideshow_rounded,
      },
      {'id': 'videos', 'label': 'Videolar', 'icon': Icons.videocam_rounded},
      {
        'id': 'others',
        'label': 'Boshqa',
        'icon': Icons.insert_drive_file_rounded,
      },
    ];

    return SizedBox(
      height: isMobile ? 60 : 72,
      child: Stack(
        children: [
          Positioned.fill(
            right: 70,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 16 : 32,
                vertical: isMobile ? 6 : 10,
              ),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, index) {
                  final filter = filters[index];
                  final isSelected = selectedFilter == filter['id'];

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FilterChip(
                      checkmarkColor: AppColors.lightBorderLight,
                      selected: isSelected,
                      labelPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 2,
                      ),
                      backgroundColor: AppColors.surface.withOpacity(0.6),
                      selectedColor: AppColors.accent.withOpacity(0.88),
                      elevation: 0,
                      pressElevation: 0,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.accent
                              : AppColors.borderLight.withOpacity(0.5),
                          width: isSelected ? 1.4 : 1.0,
                        ),
                      ),
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            filter['icon'] as IconData,
                            size: isMobile ? 18 : 20,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            filter['label'] as String,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: isMobile ? 13.5 : 15,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      onSelected: (_) {
                        onFilterChanged(filter['id'] as String);
                      },
                    ),
                  );
                },
              ),
            ),
          ),
          Positioned(
            right: 20,
            top: 0,
            bottom: 0,
            child: Center(
              child: IconButton(
                icon: Icon(
                  selectedView == 'grid'
                      ? Icons.view_list_rounded
                      : Icons.grid_view_rounded,
                  color: AppColors.textPrimary,
                ),
                onPressed: () {
                  onViewChanged(selectedView == 'grid' ? 'list' : 'grid');
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}