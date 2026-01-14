// lib/cubits/files_cubit.dart - COMPLETE VERSION WITH PERSISTENCE

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/file_model.dart';
import '../services/file_download_service.dart';
import '../services/supabase_api_service.dart';

// ============================================
// STATES
// ============================================

abstract class FilesState {}

class FilesInitial extends FilesState {}

class FilesLoading extends FilesState {}

class FilesLoaded extends FilesState {
  final List<FileModel> files;

  FilesLoaded(this.files);
}

class FilesError extends FilesState {
  final String message;

  FilesError(this.message);
}

// ============================================
// CUBIT
// ============================================

class FilesCubit extends Cubit<FilesState> {
  final SupabaseApiService _apiService;
  final FileDownloadService _downloadService = FileDownloadService();
  String? _currentLockerId;
  List<FileModel>? _cachedFiles;

  // Web uchun yuklab olingan fayllar
  final Set<String> _webDownloadedFiles = {};

  // Storage key
  static const String _storageKey = 'skybox_downloaded_files_';

  FilesCubit(this._apiService) : super(FilesInitial()) {
    if (kIsWeb) {
      _loadWebDownloads();
    }
  }

  /// Load web downloaded files from SharedPreferences
  Future<void> _loadWebDownloads() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '$_storageKey${_currentLockerId ?? 'global'}';
      final stored = prefs.getStringList(key);

      if (stored != null) {
        _webDownloadedFiles.addAll(stored);
        print('📂 Loaded ${_webDownloadedFiles.length} web downloads');
      }
    } catch (e) {
      print('⚠️ Failed to load web downloads: $e');
    }
  }

  /// Save web downloaded files to SharedPreferences
  Future<void> _saveWebDownloads() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '$_storageKey${_currentLockerId ?? 'global'}';
      await prefs.setStringList(key, _webDownloadedFiles.toList());
      print('💾 Saved ${_webDownloadedFiles.length} web downloads');
    } catch (e) {
      print('⚠️ Failed to save web downloads: $e');
    }
  }

  /// Load files with cache check
  Future<void> loadFiles(String lockerId) async {
    try {
      _currentLockerId = lockerId;

      // Load web downloads for this locker
      if (kIsWeb) {
        await _loadWebDownloads();
      }

      emit(FilesLoading());

      final files = await _apiService.getLockerFiles(lockerId);

      // Check cache
      List<FileModel> updatedFiles;
      if (kIsWeb) {
        // Web: check from downloaded set
        updatedFiles = files.map((file) {
          final isDownloaded = _webDownloadedFiles.contains(file.id);
          return file.copyWith(
            isLocallyAvailable: isDownloaded,
            status: FileStatus.completed,
            progress: 1.0,
          );
        }).toList();
      } else {
        // Mobile: check actual cache
        updatedFiles = await Future.wait(
          files.map((file) => _checkAndUpdateFileCache(file)),
        );
      }

      _cachedFiles = updatedFiles;
      emit(FilesLoaded(updatedFiles));

      print('✅ [loadFiles] Loaded ${updatedFiles.length} files');
      if (kIsWeb) {
        final downloaded = updatedFiles.where((f) => f.isLocallyAvailable).length;
        print('🌐 Web: $downloaded/${updatedFiles.length} files downloaded');
      }
    } catch (e) {
      emit(FilesError('Fayllarni yuklashda xatolik: ${e.toString()}'));
    }
  }

  /// Check if file is cached (mobile only)
  Future<FileModel> _checkAndUpdateFileCache(FileModel file) async {
    if (file.filePath == null) return file;

    try {
      final isCached = await _downloadService.isFileLocallyCached(
        file.filePath!,
        file.name,
      );

      return file.copyWith(
        isLocallyAvailable: isCached,
        status: FileStatus.completed,
        progress: 1.0,
      );
    } catch (e) {
      return file.copyWith(
        isLocallyAvailable: false,
        status: FileStatus.completed,
        progress: 1.0,
      );
    }
  }

  /// Add single file (after upload)
  Future<void> addFile(FileModel file) async {
    try {
      if (state is FilesLoaded) {
        final currentFiles = (state as FilesLoaded).files;
        final updatedFiles = [file, ...currentFiles];
        _cachedFiles = updatedFiles;
        emit(FilesLoaded(updatedFiles));
      } else {
        _cachedFiles = [file];
        emit(FilesLoaded([file]));
      }
    } catch (e) {
      emit(FilesError('Fayl qo\'shishda xatolik: ${e.toString()}'));
    }
  }

  /// Open file with download progress
  Future<void> openFile(FileModel file) async {
    if (state is! FilesLoaded) return;

    try {
      print('🔄 [openFile] Opening: ${file.name}');
      print('📍 isLocallyAvailable: ${file.isLocallyAvailable}');

      if (file.filePath == null || file.filePath!.isEmpty) {
        throw Exception('Fayl manzili topilmadi');
      }

      final currentFiles = (state as FilesLoaded).files;

      // Check if file needs download
      final needsDownload = kIsWeb
          ? !_webDownloadedFiles.contains(file.id)
          : !file.isLocallyAvailable;

      print('📥 Needs download: $needsDownload');

      if (needsDownload) {
        // FIRST TIME DOWNLOAD - Show progress UI
        final downloadingFile = file.copyWith(
          status: FileStatus.downloading,
          progress: 0.0,
        );
        _updateFileInState(currentFiles, downloadingFile);

        // Download with progress updates
        await _downloadService.downloadAndOpenFile(
          filePath: file.filePath!,
          fileName: file.name,
          lockerId: file.lockerId,
          fileType: file.type,
          onProgress: (progress) {
            final updatingFile = downloadingFile.copyWith(progress: progress);
            _updateFileInState(currentFiles, updatingFile);
          },
        );

        // Mark as downloaded
        if (kIsWeb) {
          _webDownloadedFiles.add(file.id);
          await _saveWebDownloads();
          print('✅ Saved to web downloads: ${file.id}');
        }

        final completedFile = file.copyWith(
          status: FileStatus.completed,
          progress: 1.0,
          isLocallyAvailable: true,
        );
        _updateFileInState(currentFiles, completedFile);

        print('✅ File downloaded and opened');
      } else {
        // ALREADY DOWNLOADED - Open without showing progress
        print('✅ Opening already downloaded file (no progress UI)');

        // On web, file was already downloaded in this session
        // Just open it again (from browser cache or re-fetch silently)
        await _downloadService.downloadAndOpenFile(
          filePath: file.filePath!,
          fileName: file.name,
          lockerId: file.lockerId,
          fileType: file.type,
          onProgress: (_) {
            // DON'T update state - keep UI unchanged
          },
        );

        print('✅ File opened (from cache)');
      }

    } catch (e) {
      print('❌ [openFile] Error: $e');

      // Only show error if we were downloading
      if (state is FilesLoaded) {
        final currentFiles = (state as FilesLoaded).files;
        final fileInState = currentFiles.firstWhere(
              (f) => f.id == file.id,
          orElse: () => file,
        );

        // Only update to error if file was downloading
        if (fileInState.isDownloading) {
          final errorFile = file.copyWith(
            status: FileStatus.error,
            progress: 0.0,
          );
          _updateFileInState(currentFiles, errorFile);

          emit(FilesError('${file.name} faylini ochib bo\'lmadi: ${e.toString()}'));

          await Future.delayed(const Duration(seconds: 3));
          _returnToPreviousState();
        } else {
          // File was already downloaded, just show error message
          emit(FilesError('${file.name} faylini ochib bo\'lmadi'));
          await Future.delayed(const Duration(seconds: 2));
          _returnToPreviousState();
        }
      }
    }
  }

  /// Update file in current state
  void _updateFileInState(List<FileModel> currentFiles, FileModel updatedFile) {
    final updatedFiles = currentFiles.map((f) {
      return f.id == updatedFile.id ? updatedFile : f;
    }).toList();

    _cachedFiles = updatedFiles;
    emit(FilesLoaded(updatedFiles));
  }

  /// Delete file with progress
  Future<void> deleteFile(String fileId) async {
    if (state is! FilesLoaded) return;

    final currentFiles = (state as FilesLoaded).files;
    final fileToDelete = currentFiles.firstWhere(
          (f) => f.id == fileId,
      orElse: () => throw Exception('Fayl topilmadi'),
    );

    try {
      // Show deleting state
      final deletingFile = fileToDelete.copyWith(
        status: FileStatus.deleting,
        progress: 0.0,
      );
      _updateFileInState(currentFiles, deletingFile);

      // Delete from server
      await _apiService.deleteFile(
        fileId,
        fileToDelete.filePath ?? '',
        onProgress: (progress) {
          final updatingFile = deletingFile.copyWith(progress: progress);
          _updateFileInState(currentFiles, updatingFile);
        },
      );

      // Remove from downloads
      if (kIsWeb) {
        _webDownloadedFiles.remove(fileId);
        await _saveWebDownloads();
        print('🗑️ Removed from web downloads: $fileId');
      }

      // Delete from cache (mobile)
      if (!kIsWeb && fileToDelete.filePath != null) {
        await _downloadService.deleteCachedFile(
          fileToDelete.filePath!,
          fileToDelete.name,
        );
      }

      // Remove from list
      final updatedFiles = currentFiles.where((f) => f.id != fileId).toList();
      _cachedFiles = updatedFiles;
      emit(FilesLoaded(updatedFiles));

    } catch (e) {
      emit(FilesLoaded(currentFiles));
      emit(FilesError('Fayl o\'chirishda xatolik: ${e.toString()}'));

      if (_currentLockerId != null) {
        await Future.delayed(const Duration(seconds: 2));
        await loadFiles(_currentLockerId!);
      }
    }
  }

  /// Upload file with progress
  Future<void> uploadFileWithProgress({
    required FileModel file,
    required Future<FileModel> Function(Function(double) onProgress) uploadFunction,
  }) async {
    if (state is! FilesLoaded) return;

    final currentFiles = (state as FilesLoaded).files;

    try {
      final uploadingFile = file.copyWith(
        status: FileStatus.uploading,
        progress: 0.0,
      );

      final updatedFiles = [uploadingFile, ...currentFiles];
      _cachedFiles = updatedFiles;
      emit(FilesLoaded(updatedFiles));

      final uploadedFile = await uploadFunction((progress) {
        final progressFile = uploadingFile.copyWith(progress: progress);
        _updateFileInState(updatedFiles, progressFile);
      });

      // Mark as uploaded
      if (kIsWeb) {
        _webDownloadedFiles.add(uploadedFile.id);
        await _saveWebDownloads();
      }

      final completedFile = uploadedFile.copyWith(
        status: FileStatus.completed,
        progress: 1.0,
        isLocallyAvailable: true,
      );

      _updateFileInState(updatedFiles, completedFile);

    } catch (e) {
      _cachedFiles = currentFiles;
      emit(FilesLoaded(currentFiles));
      emit(FilesError('Fayl yuklashda xatolik: ${e.toString()}'));

      await Future.delayed(const Duration(seconds: 3));
      _returnToPreviousState();
    }
  }

  /// Return to previous state
  void _returnToPreviousState() {
    if (_cachedFiles != null) {
      emit(FilesLoaded(_cachedFiles!));
    } else if (_currentLockerId != null) {
      loadFiles(_currentLockerId!);
    } else {
      emit(FilesInitial());
    }
  }

  /// Get cache size
  Future<String> getCacheSize() async {
    if (kIsWeb) {
      return '${_webDownloadedFiles.length} fayl';
    }

    try {
      final sizeInBytes = await _downloadService.getCacheSize();
      return _downloadService.formatFileSize(sizeInBytes);
    } catch (e) {
      return '0 B';
    }
  }

  /// Clear cache
  Future<void> clearCache() async {
    try {
      if (kIsWeb) {
        _webDownloadedFiles.clear();
        await _saveWebDownloads();
        print('🗑️ Cleared web downloads');
      } else {
        await _downloadService.clearCache();
      }

      if (state is FilesLoaded) {
        final currentFiles = (state as FilesLoaded).files;
        final updatedFiles = currentFiles.map((file) {
          return file.copyWith(isLocallyAvailable: false);
        }).toList();

        _cachedFiles = updatedFiles;
        emit(FilesLoaded(updatedFiles));
      }
    } catch (e) {
      emit(FilesError('Keshni tozalashda xatolik: ${e.toString()}'));
    }
  }

  /// Files count
  int get filesCount {
    if (state is FilesLoaded) {
      return (state as FilesLoaded).files.length;
    }
    return 0;
  }

  /// Total size
  int get totalSize {
    if (state is FilesLoaded) {
      return (state as FilesLoaded).files.fold(
        0,
            (sum, file) => sum + file.size,
      );
    }
    return 0;
  }

  /// Downloaded files count
  int get downloadedFilesCount {
    if (kIsWeb) {
      return _webDownloadedFiles.length;
    }
    if (state is FilesLoaded) {
      return (state as FilesLoaded).files.where((f) => f.isLocallyAvailable).length;
    }
    return 0;
  }

  /// Clear state
  void clearState() {
    _currentLockerId = null;
    _cachedFiles = null;
    _webDownloadedFiles.clear();
    emit(FilesInitial());
  }
}