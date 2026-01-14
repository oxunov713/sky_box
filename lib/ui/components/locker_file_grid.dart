import 'package:flutter/material.dart';
import '../../models/file_model.dart';
import 'telegram_file_card.dart';

class LockerFileGrid extends StatelessWidget {
  final List<FileModel> files;
  final String viewType;
  final bool isMobile;
  final Function(FileModel) onFileOpen;
  final Function(FileModel) onFileOptions;

  const LockerFileGrid({
    Key? key,
    required this.files,
    required this.viewType,
    required this.isMobile,
    required this.onFileOpen,
    required this.onFileOptions,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600 && screenWidth < 1024;

    if (viewType == 'grid') {
      return _buildGridView(screenWidth, isTablet);
    } else {
      return _buildListView();
    }
  }

  Widget _buildGridView(double screenWidth, bool isTablet) {
    final crossAxisCount = _getGridCrossAxisCount(screenWidth, isTablet);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: isMobile ? 0.85 : 0.9,
        crossAxisSpacing: isMobile ? 12 : 16,
        mainAxisSpacing: isMobile ? 12 : 16,
      ),
      itemCount: files.length,
      itemBuilder: (context, index) {
        return TelegramFileCard(
          file: files[index],
          isMobile: isMobile,
          onTap: () => onFileOpen(files[index]),
          onOptions: () => onFileOptions(files[index]),
        );
      },
    );
  }

  Widget _buildListView() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      itemCount: files.length,
      itemBuilder: (context, index) {
        return TelegramFileListTile(
          file: files[index],
          isMobile: isMobile,
          onTap: () => onFileOpen(files[index]),
          onOptions: () => onFileOptions(files[index]),
        );
      },
    );
  }

  int _getGridCrossAxisCount(double width, bool isTablet) {
    if (isMobile) return 2;
    if (isTablet) return 3;
    if (width < 1400) return 4;
    if (width < 1800) return 5;
    return 6;
  }
}