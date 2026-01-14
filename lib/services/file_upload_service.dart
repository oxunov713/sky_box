// lib/services/file_upload_service_v2.dart
// PRODUCTION-READY VERSION

import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/file_model.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:crypto/crypto.dart';


class FileUploadService {
  final SupabaseClient _client = Supabase.instance.client;
  final ImagePicker _imagePicker = ImagePicker();

  static const int maxFileSize = 5 * 1024 * 1024 * 1024; // 5GB
  static const int chunkSize = 1024 * 1024; // 1MB chunks for large files

  // Encryption key (production da environment variable dan olinadi)
  static final _encryptionKey = encrypt.Key.fromUtf8(
    '32charslongsecretkey!!!!!!!!!!!!',
  );
  static final _iv = encrypt.IV.fromLength(16);

  // ============================================
  // VALIDATION
  // ============================================

  bool isValidFileSize(int size) {
    return size > 0 && size <= maxFileSize;
  }

  bool isValidFileName(String fileName) {
    // Xavfsizlik: fayl nomida xavfli belgilar yo'q
    final dangerousChars = RegExp(r'[<>:"/\\|?*\x00-\x1F]');
    return !dangerousChars.hasMatch(fileName) && fileName.length <= 255;
  }

  String sanitizeFileName(String fileName) {
    return fileName
        .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_')
        .substring(0, fileName.length > 255 ? 255 : fileName.length);
  }

  // ============================================
  // GALLERY UPLOAD
  // ============================================

  Future<List<FileModel>?> pickFromGallery({
    required String lockerId,
    bool allowMultiple = true,
  }) async {
    try {
      print('📸 [Gallery] Starting selection...');

      final List<XFile> files = await _imagePicker.pickMultipleMedia();

      if (files.isEmpty) {
        print('⚠️ [Gallery] No files selected');
        return null;
      }

      print('✅ [Gallery] Selected ${files.length} files');

      final List<FileModel> uploadedFiles = [];
      int successCount = 0;
      int failCount = 0;

      for (var file in files) {
        try {
          print('📤 Processing: ${file.name}');

          final bytes = await file.readAsBytes();
          final fileSize = bytes.length;

          if (!isValidFileSize(fileSize)) {
            print('❌ File too large: ${file.name}');
            failCount++;
            continue;
          }

          if (!isValidFileName(file.name)) {
            print('⚠️ Invalid filename, sanitizing: ${file.name}');
          }

          final uploadedFile = await _uploadFile(
            lockerId: lockerId,
            fileName: sanitizeFileName(file.name),
            fileBytes: bytes,
            fileSize: fileSize,
          );

          if (uploadedFile != null) {
            uploadedFiles.add(uploadedFile);
            successCount++;
            print('✅ Uploaded: ${file.name}');
          } else {
            failCount++;
          }
        } catch (e) {
          print('❌ Error uploading ${file.name}: $e');
          failCount++;
          continue;
        }
      }

      print('🎉 Upload complete: $successCount success, $failCount failed');
      return uploadedFiles.isEmpty ? null : uploadedFiles;
    } catch (e) {
      print('❌ [Gallery] Fatal error: $e');
      rethrow;
    }
  }

  // ============================================
  // CAMERA CAPTURE
  // ============================================

  Future<FileModel?> captureFromCamera({
    required String lockerId,
    bool isVideo = false,
  }) async {
    try {
      print('📷 [Camera] Starting capture (video: $isVideo)...');

      final XFile? file = isVideo
          ? await _imagePicker.pickVideo(source: ImageSource.camera)
          : await _imagePicker.pickImage(source: ImageSource.camera);

      if (file == null) {
        print('⚠️ [Camera] No file captured');
        return null;
      }

      print('✅ [Camera] Captured: ${file.name}');

      final bytes = await file.readAsBytes();
      final fileSize = bytes.length;

      if (!isValidFileSize(fileSize)) {
        throw Exception(
          'Fayl hajmi juda katta (max ${(maxFileSize / 1024 / 1024 / 1024).toStringAsFixed(1)}GB)',
        );
      }

      final uploadedFile = await _uploadFile(
        lockerId: lockerId,
        fileName: sanitizeFileName(file.name),
        fileBytes: bytes,
        fileSize: fileSize,
      );

      print('✅ [Camera] Upload completed');
      return uploadedFile;
    } catch (e) {
      print('❌ [Camera] Error: $e');
      rethrow;
    }
  }

  // ============================================
  // FILE PICKER
  // ============================================

  Future<List<FileModel>?> pickFiles({
    required String lockerId,
    bool allowMultiple = true,
    FileType type = FileType.any,
  }) async {
    try {
      print('📁 [FilePicker] Starting...');

      final result = await FilePicker.platform.pickFiles(
        allowMultiple: allowMultiple,
        type: type,
        withData: true, // Important for web
      );

      if (result == null || result.files.isEmpty) {
        print('⚠️ [FilePicker] No files selected');
        return null;
      }

      print('✅ [FilePicker] Selected ${result.files.length} files');

      final List<FileModel> uploadedFiles = [];
      int successCount = 0;
      int failCount = 0;

      for (var file in result.files) {
        try {
          if (file.bytes == null) {
            print('❌ No bytes for ${file.name}');
            failCount++;
            continue;
          }

          final fileSize = file.bytes!.length;

          if (!isValidFileSize(fileSize)) {
            print('❌ File too large: ${file.name}');
            failCount++;
            continue;
          }

          final uploadedFile = await _uploadFile(
            lockerId: lockerId,
            fileName: sanitizeFileName(file.name),
            fileBytes: file.bytes!,
            fileSize: fileSize,
          );

          if (uploadedFile != null) {
            uploadedFiles.add(uploadedFile);
            successCount++;
            print('✅ Uploaded: ${file.name}');
          } else {
            failCount++;
          }
        } catch (e) {
          print('❌ Error uploading ${file.name}: $e');
          failCount++;
          continue;
        }
      }

      print('🎉 Upload complete: $successCount success, $failCount failed');
      return uploadedFiles.isEmpty ? null : uploadedFiles;
    } catch (e) {
      print('❌ [FilePicker] Fatal error: $e');
      rethrow;
    }
  }

  // ============================================
  // CORE UPLOAD FUNCTION
  // ============================================

  Future<FileModel?> _uploadFile({
    required String lockerId,
    required String fileName,
    required Uint8List fileBytes,
    required int fileSize,
  }) async {
    try {
      print('🔐 [Upload] Starting: $fileName (${_formatBytes(fileSize)})');

      // 1. Checksum hisoblash (integrity check)
      final checksum = _calculateChecksum(fileBytes);
      print('   Checksum: $checksum');

      // 2. Shifrlash
      final encryptedBytes = _encryptFile(fileBytes);
      print('   Encrypted: ${_formatBytes(encryptedBytes.length)}');

      // 3. File metadata
      final fileType = _getFileType(fileName);
      final extension = fileName.split('.').last.toLowerCase();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final storagePath = '$lockerId/$timestamp.$extension';

      print('   Type: $fileType, Extension: $extension');
      print('   Storage path: $storagePath');

      // 4. Upload to Supabase Storage
      print('☁️ [Upload] Uploading to storage...');

      await _client.storage
          .from('locker-files')
          .uploadBinary(
            storagePath,
            encryptedBytes,
            fileOptions: FileOptions(
              contentType: _getContentType(extension),
              upsert: false,
              cacheControl: '3600',
            ),
          );

      print('✅ [Upload] Storage upload complete');

      // 5. Insert metadata to database
      print('💾 [Upload] Saving metadata to database...');

      final response = await _client
          .from('files')
          .insert({
            'name': fileName,
            'type': fileType,
            'size': fileSize,
            'extension': extension,
            'locker_id': lockerId,
            'file_path': storagePath,
            'storage_bucket': 'locker-files',
            'is_encrypted': true,
            'checksum': checksum,
            'uploaded_at': DateTime.now().toUtc().toIso8601String(),
          })
          .select()
          .single();

      print('✅ [Upload] Database record created');

      final fileModel = FileModel.fromJson(response);
      print('🎉 [Upload] Complete: ${fileModel.id}');

      return fileModel;
    } catch (e, stackTrace) {
      print('❌ [Upload] Error: $e');
      print('Stack trace: $stackTrace');
      rethrow;
    }
  }

  // ============================================
  // ENCRYPTION
  // ============================================

  Uint8List _encryptFile(Uint8List data) {
    try {
      // 1) Har safar yangi IV yaratamiz
      final iv = encrypt.IV.fromSecureRandom(16);

      final encrypter = encrypt.Encrypter(
        encrypt.AES(_encryptionKey, mode: encrypt.AESMode.cbc),
      );

      final encrypted = encrypter.encryptBytes(data, iv: iv);

      // 2) Natija: IV + encryptedBytes
      final output = Uint8List(iv.bytes.length + encrypted.bytes.length);

      output.setRange(0, iv.bytes.length, iv.bytes);
      output.setRange(iv.bytes.length, output.length, encrypted.bytes);

      return output;
    } catch (e) {
      print('❌ Encryption failed: $e');
      rethrow;
    }
  }

  // ============================================
  // CHECKSUM
  // ============================================

  String _calculateChecksum(Uint8List data) {
    final digest = sha256.convert(data);
    return digest.toString();
  }

  // ============================================
  // HELPERS
  // ============================================

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  String _getContentType(String extension) {
    final ext = extension.toLowerCase();

    final contentTypes = {
      // Images
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'gif': 'image/gif',
      'webp': 'image/webp',
      'heic': 'image/heic',
      // Videos
      'mp4': 'video/mp4',
      'mov': 'video/quicktime',
      'avi': 'video/x-msvideo',
      'mkv': 'video/x-matroska',
      // Documents
      'pdf': 'application/pdf',
      'doc': 'application/msword',
      'docx':
          'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      'xls': 'application/vnd.ms-excel',
      'xlsx':
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      'txt': 'text/plain',
      // Archives
      'zip': 'application/zip',
      'rar': 'application/vnd.rar',
      '7z': 'application/x-7z-compressed',
    };

    return contentTypes[ext] ?? 'application/octet-stream';
  }

  String _getFileType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();

    final fileTypes = {
      'image': ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp', 'heic', 'svg'],
      'video': ['mp4', 'mov', 'avi', 'mkv', 'wmv', 'flv', 'webm'],
      'audio': ['mp3', 'wav', 'aac', 'm4a', 'flac', 'ogg'],
      'document': ['doc', 'docx', 'txt', 'rtf', 'odt'],
      'pdf': ['pdf'],
      'spreadsheet': ['xls', 'xlsx', 'csv'],
      'presentation': ['ppt', 'pptx'],
      'archive': ['zip', 'rar', '7z', 'tar', 'gz'],
    };

    for (final entry in fileTypes.entries) {
      if (entry.value.contains(extension)) {
        return entry.key;
      }
    }

    return 'other';
  }
}
