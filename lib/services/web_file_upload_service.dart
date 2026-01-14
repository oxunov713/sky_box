// lib/services/web_file_upload_service.dart

import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/file_model.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:crypto/crypto.dart';
import 'dart:convert';

class WebFileUploadService {
  final SupabaseClient _client = Supabase.instance.client;

  static const int maxFileSize = 5 * 1024 * 1024 * 1024; // 5GB
  static final _encryptionKey = encrypt.Key.fromUtf8('32charslongsecretkey!!!!!!!!!!!!');
  static final _iv = encrypt.IV.fromLength(16);

  Future<List<FileModel>?> pickFiles({
    required String lockerId,
    bool allowMultiple = true,
  }) async {
    try {
      print('🌐 [Web Upload] Starting file picker...');

      final result = await FilePicker.platform.pickFiles(
        allowMultiple: allowMultiple,
        type: FileType.any,
        withData: true,
      );

      if (result == null || result.files.isEmpty) {
        print('⚠️ No files selected');
        return null;
      }

      print('✅ Selected ${result.files.length} files');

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

          if (fileSize > maxFileSize) {
            print('❌ File too large: ${file.name}');
            failCount++;
            continue;
          }

          final uploadedFile = await _uploadFile(
            lockerId: lockerId,
            fileName: _sanitizeFileName(file.name),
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
        }
      }

      print('🎉 Upload complete: $successCount success, $failCount failed');
      return uploadedFiles.isEmpty ? null : uploadedFiles;
    } catch (e) {
      print('❌ [Web Upload] Fatal error: $e');
      rethrow;
    }
  }

  Future<FileModel?> _uploadFile({
    required String lockerId,
    required String fileName,
    required Uint8List fileBytes,
    required int fileSize,
  }) async {
    try {
      print('🔐 [Upload] Starting: $fileName (${_formatBytes(fileSize)})');

      // 1. Checksum
      final checksum = _calculateChecksum(fileBytes);
      print('   Checksum: $checksum');

      // 2. Encrypt
      final encryptedBytes = _encryptFile(fileBytes);
      print('   Encrypted: ${_formatBytes(encryptedBytes.length)}');

      // 3. File metadata
      final fileType = _getFileType(fileName);
      final extension = fileName.split('.').last.toLowerCase();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final storagePath = '$lockerId/$timestamp.$extension';

      print('   Type: $fileType, Extension: $extension');
      print('   Storage path: $storagePath');

      // 4. Upload to Storage
      await _client.storage.from('locker-files').uploadBinary(
        storagePath,
        encryptedBytes,
        fileOptions: FileOptions(
          contentType: _getContentType(extension),
          upsert: false,
        ),
      );

      print('✅ Storage upload complete');

      // 5. Database record
      final response = await _client.from('files').insert({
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
      }).select().single();

      print('✅ Database record created');

      return FileModel.fromJson(response);
    } catch (e, stackTrace) {
      print('❌ [Upload] Error: $e');
      print('Stack trace: $stackTrace');
      rethrow;
    }
  }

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


  String _calculateChecksum(Uint8List data) {
    final digest = sha256.convert(data);
    return digest.toString();
  }

  String _sanitizeFileName(String fileName) {
    return fileName
        .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_')
        .substring(0, fileName.length > 255 ? 255 : fileName.length);
  }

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
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'gif': 'image/gif',
      'webp': 'image/webp',
      'mp4': 'video/mp4',
      'mov': 'video/quicktime',
      'pdf': 'application/pdf',
      'doc': 'application/msword',
      'docx': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      'txt': 'text/plain',
      'zip': 'application/zip',
    };
    return contentTypes[ext] ?? 'application/octet-stream';
  }

  String _getFileType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    final fileTypes = {
      'image': ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp', 'svg'],
      'video': ['mp4', 'mov', 'avi', 'mkv', 'wmv', 'flv', 'webm'],
      'audio': ['mp3', 'wav', 'aac', 'm4a', 'flac'],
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