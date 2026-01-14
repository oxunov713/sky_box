// lib/services/file_download_service.dart

import 'dart:typed_data';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:universal_html/html.dart' as html;
import 'package:crypto/crypto.dart';
import 'dart:convert';

class FileDownloadService {
  final SupabaseClient _client = Supabase.instance.client;
  final Dio _dio = Dio();

  static final _encryptionKey = encrypt.Key.fromUtf8(
    '32charslongsecretkey!!!!!!!!!!!!',
  );

  Directory? _cacheDir;

  FileDownloadService() {
    _initCacheDirectory();
    _configureDio();
  }

  void _configureDio() {
    _dio.options = BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(minutes: 5),
      sendTimeout: const Duration(minutes: 5),
    );
  }

  Future<void> _initCacheDirectory() async {
    if (kIsWeb) return;

    try {
      final appDir = await getApplicationDocumentsDirectory();
      _cacheDir = Directory('${appDir.path}/skybox_files');

      if (!await _cacheDir!.exists()) {
        await _cacheDir!.create(recursive: true);
        print('✅ Cache directory created: ${_cacheDir!.path}');
      }
    } catch (e) {
      print('❌ Failed to create cache directory: $e');
    }
  }

  String _getCacheKey(String filePath) {
    final bytes = utf8.encode(filePath);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  String _getCachedFilePath(String fileName, String cacheKey) {
    return '${_cacheDir!.path}/$cacheKey-$fileName';
  }

  /// Check if file is cached
  Future<bool> isFileLocallyCached(String filePath, String fileName) async {
    if (kIsWeb || _cacheDir == null) return false;

    try {
      final cacheKey = _getCacheKey(filePath);
      final cachedPath = _getCachedFilePath(fileName, cacheKey);
      final file = File(cachedPath);
      return await file.exists();
    } catch (e) {
      return false;
    }
  }

  /// Get cached file
  Future<File?> _getCachedFile(String filePath, String fileName) async {
    if (kIsWeb || _cacheDir == null) return null;

    try {
      final cacheKey = _getCacheKey(filePath);
      final cachedPath = _getCachedFilePath(fileName, cacheKey);
      final file = File(cachedPath);

      if (await file.exists()) {
        print('✅ Found cached file: $cachedPath');
        return file;
      }
    } catch (e) {
      print('⚠️ Cache check error: $e');
    }

    return null;
  }

  /// Save to cache
  Future<File?> _saveToCache(
      Uint8List bytes,
      String filePath,
      String fileName,
      ) async {
    if (kIsWeb || _cacheDir == null) return null;

    try {
      final cacheKey = _getCacheKey(filePath);
      final cachedPath = _getCachedFilePath(fileName, cacheKey);
      final file = File(cachedPath);

      await file.writeAsBytes(bytes);
      print('✅ Saved to cache: $cachedPath');

      return file;
    } catch (e) {
      print('❌ Failed to save to cache: $e');
      return null;
    }
  }

  /// Download and open file with progress
  Future<void> downloadAndOpenFile({
    required String filePath,
    required String fileName,
    required String lockerId,
    required String fileType,
    Function(double)? onProgress,
  }) async {
    try {
      print('📥 [Download] Starting: $fileName');

      // Check cache first
      final cachedFile = await _getCachedFile(filePath, fileName);
      if (cachedFile != null) {
        print('🎯 Using cached file');
        onProgress?.call(1.0);

        if (kIsWeb) {
          final bytes = await cachedFile.readAsBytes();
          await _openFileWeb(bytes, fileName);
        } else {
          await _openFileMobile(cachedFile, fileName, fileType);
        }
        return;
      }

      // Download from storage
      onProgress?.call(0.1);
      final encryptedBytes = await _downloadFromStorage(
        filePath,
        onProgress: (progress) {
          onProgress?.call(0.1 + (progress * 0.8));
        },
      );

      // Decrypt
      onProgress?.call(0.9);
      final decryptedBytes = _decryptFile(encryptedBytes);

      // Save to cache
      await _saveToCache(decryptedBytes, filePath, fileName);
      onProgress?.call(0.95);

      // Open file
      if (kIsWeb) {
        await _openFileWeb(decryptedBytes, fileName);
      } else {
        final tempFile = await _saveTempFile(decryptedBytes, fileName);
        await _openFileMobile(tempFile, fileName, fileType);
      }

      onProgress?.call(1.0);
      print('✅ File opened successfully');
    } catch (e, stackTrace) {
      print('❌ [Download] Error: $e');
      print('Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// Open cached file without downloading
  Future<void> openCachedFile(String filePath, String fileName) async {
    try {
      final cachedFile = await _getCachedFile(filePath, fileName);

      if (cachedFile == null) {
        throw Exception('Fayl keshda topilmadi');
      }

      if (kIsWeb) {
        final bytes = await cachedFile.readAsBytes();
        await _openFileWeb(bytes, fileName);
      } else {
        final result = await OpenFile.open(cachedFile.path);
        if (result.type != ResultType.done) {
          throw Exception('Fayl ochilmadi: ${result.message}');
        }
      }
    } catch (e) {
      print('❌ Open cached file error: $e');
      rethrow;
    }
  }

  Future<Uint8List> _downloadFromStorage(
      String filePath, {
        Function(double)? onProgress,
      }) async {
    try {
      final signedUrl = await _client.storage
          .from('locker-files')
          .createSignedUrl(filePath, 3600);

      print('📡 Downloading from: $signedUrl');

      final response = await _dio.get<List<int>>(
        signedUrl,
        options: Options(responseType: ResponseType.bytes),
        onReceiveProgress: (received, total) {
          if (total != -1 && onProgress != null) {
            final progress = received / total;
            onProgress(progress);
            print('⬇️ Download progress: ${(progress * 100).toStringAsFixed(1)}%');
          }
        },
      );

      if (response.data == null || response.data!.isEmpty) {
        throw Exception('Fayl bo\'sh');
      }

      return Uint8List.fromList(response.data!);
    } catch (e) {
      print('❌ Storage download error: $e');
      throw Exception('Faylni yuklab bo\'lmadi: $e');
    }
  }

  Uint8List _decryptFile(Uint8List encryptedBytes) {
    try {
      print('🔓 Decrypting ${encryptedBytes.length} bytes...');

      final ivBytes = encryptedBytes.sublist(0, 16);
      final iv = encrypt.IV(ivBytes);
      final data = encryptedBytes.sublist(16);

      final encrypter = encrypt.Encrypter(
        encrypt.AES(_encryptionKey, mode: encrypt.AESMode.cbc),
      );

      final decrypted = encrypter.decryptBytes(
        encrypt.Encrypted(data),
        iv: iv,
      );

      return Uint8List.fromList(decrypted);
    } catch (e, s) {
      print('❌ Decryption error: $e');
      print(s);
      throw Exception('Faylni deshifrlashda xatolik: $e');
    }
  }

  Future<File> _saveTempFile(Uint8List bytes, String fileName) async {
    final tempDir = await getTemporaryDirectory();
    final filePath = '${tempDir.path}/$fileName';
    final file = File(filePath);
    await file.writeAsBytes(bytes);
    return file;
  }

  Future<void> _openFileWeb(Uint8List bytes, String fileName) async {
    try {
      print('🌐 Opening file in web: $fileName');

      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..download = fileName
        ..style.display = 'none';

      html.document.body?.append(anchor);
      anchor.click();

      await Future.delayed(const Duration(milliseconds: 100));
      anchor.remove();
      html.Url.revokeObjectUrl(url);

      print('✅ Web download triggered');
    } catch (e) {
      print('❌ Web open error: $e');
      throw Exception('Web da faylni ochib bo\'lmadi: $e');
    }
  }

  Future<void> _openFileMobile(
      File file,
      String fileName,
      String fileType,
      ) async {
    try {
      print('📱 Opening file in mobile: $fileName');

      final result = await OpenFile.open(file.path);

      if (result.type != ResultType.done) {
        throw Exception('Fayl ochilmadi: ${result.message}');
      }

      print('✅ File opened with system app');
    } catch (e) {
      print('❌ Mobile open error: $e');
      throw Exception('Mobile da faylni ochib bo\'lmadi: $e');
    }
  }

  Future<void> clearCache() async {
    if (kIsWeb || _cacheDir == null) return;

    try {
      if (await _cacheDir!.exists()) {
        await _cacheDir!.delete(recursive: true);
        await _cacheDir!.create();
        print('✅ Cache cleared');
      }
    } catch (e) {
      print('❌ Failed to clear cache: $e');
    }
  }

  Future<int> getCacheSize() async {
    if (kIsWeb || _cacheDir == null) return 0;

    try {
      if (!await _cacheDir!.exists()) return 0;

      int totalSize = 0;
      await for (var entity in _cacheDir!.list(recursive: true)) {
        if (entity is File) {
          totalSize += await entity.length();
        }
      }

      return totalSize;
    } catch (e) {
      print('❌ Failed to get cache size: $e');
      return 0;
    }
  }

  Future<void> deleteCachedFile(String filePath, String fileName) async {
    if (kIsWeb || _cacheDir == null) return;

    try {
      final cacheKey = _getCacheKey(filePath);
      final cachedPath = _getCachedFilePath(fileName, cacheKey);
      final file = File(cachedPath);

      if (await file.exists()) {
        await file.delete();
        print('✅ Deleted cached file: $cachedPath');
      }
    } catch (e) {
      print('❌ Failed to delete cached file: $e');
    }
  }

  bool isValidFileForOpening(int fileSize, String fileType) {
    const maxSize = 500 * 1024 * 1024;
    if (fileSize > maxSize) {
      throw Exception(
        'Fayl juda katta (max ${(maxSize / 1024 / 1024).toStringAsFixed(0)}MB)',
      );
    }
    return true;
  }

  String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}