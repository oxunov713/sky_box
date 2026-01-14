import 'package:flutter/material.dart';
import '../../models/file_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/file_utils.dart';

void showLockerFileOptions({
  required BuildContext context,
  required FileModel file,
  required VoidCallback onOpen,
  required VoidCallback onDownload,
  required VoidCallback onShare,
  required VoidCallback onDelete,
}) {
  final isMobile = MediaQuery.of(context).size.width < 600;

  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => Container(
      padding: EdgeInsets.all(isMobile ? 20 : 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            file.name,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: isMobile ? 16 : 18,
              color: AppColors.textPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),

          _FileOption(
            icon: Icons.download_rounded,
            title: 'Yuklab olish',
            isMobile: isMobile,
            onTap: () {
              Navigator.pop(context);
              onDownload();
            },
          ),
          _FileOption(
            icon: Icons.share_rounded,
            title: 'Ulashish',
            isMobile: isMobile,
            onTap: () {
              Navigator.pop(context);
              onShare();
            },
          ),
          _FileOption(
            icon: Icons.info_rounded,
            title: 'Ma\'lumot',
            isMobile: isMobile,
            onTap: () {
              Navigator.pop(context);
              _showFileInfo(context, file, isMobile);
            },
          ),
          _FileOption(
            icon: Icons.delete_rounded,
            title: 'O\'chirish',
            isMobile: isMobile,
            color: AppColors.error,
            onTap: () {
              Navigator.pop(context);
              onDelete();
            },
          ),
        ],
      ),
    ),
  );
}

class _FileOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isMobile;
  final Color? color;
  final VoidCallback onTap;

  const _FileOption({
    Key? key,
    required this.icon,
    required this.title,
    required this.isMobile,
    this.color,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        size: isMobile ? 24 : 28,
        color: color ?? AppColors.textPrimary,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: isMobile ? 15 : 17,
          color: color ?? AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: onTap,
    );
  }
}

void _showFileInfo(BuildContext context, FileModel file, bool isMobile) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.surfaceCard,
      title: Text(
        'Fayl ma\'lumoti',
        style: TextStyle(
          fontSize: isMobile ? 18 : 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InfoRow(
            label: 'Nomi:',
            value: file.name,
            isMobile: isMobile,
          ),
          const SizedBox(height: 12),
          _InfoRow(
            label: 'Hajmi:',
            value: file.formattedSize,
            isMobile: isMobile,
          ),
          const SizedBox(height: 12),
          _InfoRow(
            label: 'Turi:',
            value: file.type.toUpperCase(),
            isMobile: isMobile,
          ),
          const SizedBox(height: 12),
          _InfoRow(
            label: 'Yuklangan:',
            value: FileUtils.formatDate(file.uploadedAt),
            isMobile: isMobile,
          ),
          const SizedBox(height: 12),
          _InfoRow(
            label: 'Shifrlangan:',
            value: file.isEncrypted ? 'Ha' : 'Yo\'q',
            isMobile: isMobile,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Yopish',
            style: TextStyle(fontSize: isMobile ? 14 : 16),
          ),
        ),
      ],
    ),
  );
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isMobile;

  const _InfoRow({
    Key? key,
    required this.label,
    required this.value,
    required this.isMobile,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
            fontSize: isMobile ? 13 : 15,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: isMobile ? 13 : 15,
            ),
          ),
        ),
      ],
    );
  }
}