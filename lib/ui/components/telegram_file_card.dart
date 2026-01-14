// lib/pages/components/telegram_file_card.dart - FIXED VERSION

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../models/file_model.dart';
import '../../utils/app_colors.dart';
import '../../cubits/files_cubit.dart';

class TelegramFileCard extends StatelessWidget {
  final FileModel file;
  final bool isMobile;
  final VoidCallback onTap;
  final VoidCallback onOptions;

  const TelegramFileCard({
    Key? key,
    required this.file,
    required this.isMobile,
    required this.onTap,
    required this.onOptions,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FilesCubit, FilesState>(
      builder: (context, state) {
        // Get updated file from state
        FileModel currentFile = file;

        if (state is FilesLoaded) {
          currentFile = state.files.firstWhere(
                (f) => f.id == file.id,
            orElse: () => file,
          );
        }

        return GestureDetector(
          onTap: currentFile.isProcessing ? null : onTap,
          onLongPress: onOptions,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.borderLight,
                width: 1,
              ),
            ),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // File preview area
                    Expanded(
                      child: _buildPreviewArea(currentFile),
                    ),

                    // File info
                    _buildFileInfo(currentFile),
                  ],
                ),

                // Options button (top-right)
                if (!currentFile.isProcessing)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: _buildOptionsButton(),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPreviewArea(FileModel file) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _getFileTypeColor(file.type).withOpacity(0.1),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Center(
        child: _buildCenterIcon(file),
      ),
    );
  }

  Widget _buildCenterIcon(FileModel file) {
    // PRIORITY 1: DOWNLOADING STATE - Show download progress
    if (file.isDownloading) {
      return _buildProgressIndicator(file, isDownloading: true);
    }

    // PRIORITY 2: UPLOADING STATE - Show upload progress
    if (file.isUploading) {
      return _buildProgressIndicator(file, isDownloading: false);
    }

    // PRIORITY 3: DELETING STATE - Show delete progress
    if (file.isDeleting) {
      return _buildDeletingIndicator(file);
    }

    // PRIORITY 4: Check if file needs download (NOT cached on mobile/web)
    // Web: isLocallyAvailable is always false, show download icon
    // Mobile: show download icon only if not cached
    if (!file.isLocallyAvailable) {
      return _buildDownloadIcon(file);
    }

    // PRIORITY 5: File is cached/available - Show file type icon
    return _buildFileTypeIcon(file);
  }

  // Download icon (shown when file NOT downloaded yet)
  Widget _buildDownloadIcon(FileModel file) {
    final color = _getFileTypeColor(file.type);

    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(
        Icons.download_rounded,
        size: 40,
        color: color,
      ),
    );
  }

  // File type icon (shown when file is downloaded/cached)
  Widget _buildFileTypeIcon(FileModel file) {
    final icon = _getFileIcon(file.type);
    final color = _getFileTypeColor(file.type);

    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Icon(
        icon,
        size: 40,
        color: color,
      ),
    );
  }

  // Progress indicator (downloading/uploading)
  Widget _buildProgressIndicator(FileModel file, {required bool isDownloading}) {
    final color = _getFileTypeColor(file.type);

    return Stack(
      alignment: Alignment.center,
      children: [
        // Background circle
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border: Border.all(
              color: AppColors.borderLight,
              width: 2,
            ),
          ),
        ),

        // Progress circle
        SizedBox(
          width: 80,
          height: 80,
          child: CircularProgressIndicator(
            value: file.progress,
            strokeWidth: 3,
            backgroundColor: Colors.transparent,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),

        // Icon and percentage
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isDownloading ? Icons.download_rounded : Icons.upload_rounded,
              size: 28,
              color: color,
            ),
            const SizedBox(height: 4),
            Text(
              '${(file.progress * 100).toInt()}%',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Deleting indicator
  Widget _buildDeletingIndicator(FileModel file) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border: Border.all(
              color: AppColors.error.withOpacity(0.3),
              width: 2,
            ),
          ),
        ),
        SizedBox(
          width: 80,
          height: 80,
          child: CircularProgressIndicator(
            value: file.progress,
            strokeWidth: 3,
            backgroundColor: Colors.transparent,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.error),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.delete_outline_rounded,
              size: 28,
              color: AppColors.error,
            ),
            const SizedBox(height: 4),
            Text(
              '${(file.progress * 100).toInt()}%',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.error,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFileInfo(FileModel file) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            file.name,
            style: TextStyle(
              fontSize: isMobile ? 13 : 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: _getFileTypeColor(file.type).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  file.extension.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: _getFileTypeColor(file.type),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                file.formattedSize,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              // Show cache indicator for downloaded files
              if (file.isLocallyAvailable) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.offline_pin_rounded,
                  size: 14,
                  color: AppColors.success,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOptionsButton() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(
          Icons.more_vert_rounded,
          size: 18,
          color: AppColors.textMuted,
        ),
        onPressed: onOptions,
      ),
    );
  }

  IconData _getFileIcon(String type) {
    switch (type) {
      case 'image':
        return Icons.image_rounded;
      case 'video':
        return Icons.play_circle_rounded;
      case 'audio':
        return Icons.audio_file_rounded;
      case 'document':
        return Icons.description_rounded;
      case 'pdf':
        return Icons.picture_as_pdf_rounded;
      case 'spreadsheet':
        return Icons.table_chart_rounded;
      case 'presentation':
        return Icons.slideshow_rounded;
      case 'archive':
        return Icons.folder_zip_rounded;
      default:
        return Icons.insert_drive_file_rounded;
    }
  }

  Color _getFileTypeColor(String type) {
    switch (type) {
      case 'image':
        return const Color(0xFF4CAF50);
      case 'video':
        return const Color(0xFFFF5722);
      case 'audio':
        return const Color(0xFF9C27B0);
      case 'document':
        return const Color(0xFF2196F3);
      case 'pdf':
        return const Color(0xFFF44336);
      case 'spreadsheet':
        return const Color(0xFF4CAF50);
      case 'presentation':
        return const Color(0xFFFF9800);
      case 'archive':
        return const Color(0xFF795548);
      default:
        return const Color(0xFF607D8B);
    }
  }
}

// ========================================
// LIST VIEW VERSION
// ========================================

class TelegramFileListTile extends StatelessWidget {
  final FileModel file;
  final bool isMobile;
  final VoidCallback onTap;
  final VoidCallback onOptions;

  const TelegramFileListTile({
    Key? key,
    required this.file,
    required this.isMobile,
    required this.onTap,
    required this.onOptions,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FilesCubit, FilesState>(
      builder: (context, state) {
        FileModel currentFile = file;

        if (state is FilesLoaded) {
          currentFile = state.files.firstWhere(
                (f) => f.id == file.id,
            orElse: () => file,
          );
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.borderLight,
              width: 1,
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: _buildLeading(currentFile),
            title: Text(
              currentFile.name,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: _getFileTypeColor(currentFile.type).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      currentFile.extension.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _getFileTypeColor(currentFile.type),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    currentFile.formattedSize,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  if (currentFile.isLocallyAvailable) ...[
                    const SizedBox(width: 8),
                    Icon(
                      Icons.offline_pin_rounded,
                      size: 12,
                      color: AppColors.success,
                    ),
                  ],
                ],
              ),
            ),
            trailing: currentFile.isProcessing
                ? SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                value: currentFile.progress,
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(
                  _getFileTypeColor(currentFile.type),
                ),
              ),
            )
                : IconButton(
              icon: Icon(
                Icons.more_vert_rounded,
                color: AppColors.textMuted,
              ),
              onPressed: onOptions,
            ),
            onTap: currentFile.isProcessing ? null : onTap,
          ),
        );
      },
    );
  }

  Widget _buildLeading(FileModel file) {
    final color = _getFileTypeColor(file.type);

    // PRIORITY 1: Show progress if processing
    if (file.isProcessing) {
      return Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.1),
            ),
          ),
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              value: file.progress,
              strokeWidth: 2.5,
              backgroundColor: Colors.transparent,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          Icon(
            file.isUploading
                ? Icons.upload_rounded
                : file.isDeleting
                ? Icons.delete_outline_rounded
                : Icons.download_rounded,
            size: 20,
            color: color,
          ),
        ],
      );
    }

    // PRIORITY 2: Show download icon if not cached
    if (!file.isLocallyAvailable) {
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withOpacity(0.1),
        ),
        child: Icon(
          Icons.download_rounded,
          size: 24,
          color: color,
        ),
      );
    }

    // PRIORITY 3: Show file type icon (file is cached)
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(0.1),
      ),
      child: Icon(
        _getFileIcon(file.type),
        size: 24,
        color: color,
      ),
    );
  }

  IconData _getFileIcon(String type) {
    switch (type) {
      case 'image':
        return Icons.image_rounded;
      case 'video':
        return Icons.play_circle_rounded;
      case 'audio':
        return Icons.audio_file_rounded;
      case 'document':
        return Icons.description_rounded;
      case 'pdf':
        return Icons.picture_as_pdf_rounded;
      case 'spreadsheet':
        return Icons.table_chart_rounded;
      case 'presentation':
        return Icons.slideshow_rounded;
      case 'archive':
        return Icons.folder_zip_rounded;
      default:
        return Icons.insert_drive_file_rounded;
    }
  }

  Color _getFileTypeColor(String type) {
    switch (type) {
      case 'image':
        return const Color(0xFF4CAF50);
      case 'video':
        return const Color(0xFFFF5722);
      case 'audio':
        return const Color(0xFF9C27B0);
      case 'document':
        return const Color(0xFF2196F3);
      case 'pdf':
        return const Color(0xFFF44336);
      case 'spreadsheet':
        return const Color(0xFF4CAF50);
      case 'presentation':
        return const Color(0xFFFF9800);
      case 'archive':
        return const Color(0xFF795548);
      default:
        return const Color(0xFF607D8B);
    }
  }
}