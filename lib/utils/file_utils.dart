import 'package:flutter/material.dart';
import 'app_colors.dart';

class FileUtils {
  static IconData getFileIcon(String type) {
    switch (type.toLowerCase()) {
      case 'image':
        return Icons.image_rounded;
      case 'document':
        return Icons.description_rounded;
      case 'video':
        return Icons.videocam_rounded;
      case 'audio':
        return Icons.audiotrack_rounded;
      case 'pdf':
        return Icons.picture_as_pdf_rounded;
      case 'zip':
        return Icons.folder_zip_rounded;
      case 'presentation':
      case 'ppt':
      case 'pptx':
        return Icons.slideshow;
      default:
        return Icons.insert_drive_file_rounded;
    }
  }

  static Color getFileColor(String type) {
    switch (type.toLowerCase()) {
      case 'image':
        return Colors.purple;
      case 'document':
        return Colors.blue;
      case 'video':
        return Colors.red;
      case 'audio':
        return Colors.orange;
      case 'pdf':
        return Colors.red;
      case 'zip':
        return Colors.amber;
      case 'presentation':
      case 'ppt':
      case 'pptx':
        return Colors.pinkAccent;
      default:
        return AppColors.textMuted;
    }
  }

  static String formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Hozir';
        }
        return '${difference.inMinutes} daqiqa oldin';
      }
      return '${difference.inHours} soat oldin';
    } else if (difference.inDays == 1) {
      return 'Kecha';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} kun oldin';
    } else if (difference.inDays < 30) {
      return '${(difference.inDays / 7).floor()} hafta oldin';
    } else {
      return '${date.day}.${date.month}.${date.year}';
    }
  }

  static String formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }
}