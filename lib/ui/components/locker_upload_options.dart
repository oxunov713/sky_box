import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../utils/app_colors.dart';

void showLockerUploadOptions({
  required BuildContext context,
  required VoidCallback onGalleryUpload,
  required VoidCallback onCameraUpload,
  required VoidCallback onFileUpload,
}) {
  final isMobile = MediaQuery.of(context).size.width < 600;
  final bool isWebPlatform = kIsWeb;

  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    isScrollControlled: true,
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
            'Fayl yuklash',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              fontSize: isMobile ? 18 : 22,
            ),
          ),
          const SizedBox(height: 20),
          if (!isWebPlatform) ...[
            _UploadOption(
              icon: Icons.photo_library_rounded,
              title: 'Galereyadan',
              subtitle: 'Rasm yoki video tanlang',
              color: Colors.purple,
              isMobile: isMobile,
              onTap: () {
                Navigator.pop(context);
                onGalleryUpload();
              },
            ),
            const SizedBox(height: 12),
            _UploadOption(
              icon: Icons.camera_alt_rounded,
              title: 'Kamera',
              subtitle: 'Yangi rasm yoki video oling',
              color: Colors.blue,
              isMobile: isMobile,
              onTap: () {
                Navigator.pop(context);
                onCameraUpload();
              },
            ),
            const SizedBox(height: 12),
          ],
          _UploadOption(
            icon: Icons.folder_rounded,
            title: 'Fayllar',
            subtitle: 'Ixtiyoriy fayl yuklang',
            color: Colors.orange,
            isMobile: isMobile,
            onTap: () {
              Navigator.pop(context);
              onFileUpload();
            },
          ),
          SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 20),
        ],
      ),
    ),
  );
}

class _UploadOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool isMobile;
  final VoidCallback onTap;

  const _UploadOption({
    Key? key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.isMobile,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.all(isMobile ? 14 : 18),
        leading: Container(
          padding: EdgeInsets.all(isMobile ? 10 : 12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: isMobile ? 24 : 28),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            fontSize: isMobile ? 15 : 17,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: isMobile ? 12 : 14,
            color: AppColors.textMuted,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios_rounded,
          size: isMobile ? 16 : 18,
          color: AppColors.textMuted,
        ),
        onTap: onTap,
      ),
    );
  }
}