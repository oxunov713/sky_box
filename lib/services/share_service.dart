import 'package:share_plus/share_plus.dart';
import 'package:flutter/material.dart';
import 'package:skybox/services/supabase_api_service.dart';

import '../models/file_model.dart';
import '../utils/app_colors.dart';

void shareFileSecure({
  required FileModel file,
  required SupabaseApiService apiService,
  required BuildContext context,
}) async {
  if (file.filePath == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fayl topilmadi'),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
    return;
  }

  try {
    final signedUrl = await apiService.getSignedFileUrl(file.filePath!);

    await SharePlus.instance.share(
      ShareParams(text: "Faylni yuklab olish: $signedUrl"),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Ulashda xatolik: $e'),
        backgroundColor: AppColors.error,
      ),
    );
  }
}
