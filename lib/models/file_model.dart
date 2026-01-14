// lib/models/file_model.dart - UPDATED VERSION

class FileModel {
  final String id;
  final String name;
  final String type;
  final int size;
  final String extension;
  final String lockerId;
  final String? filePath;
  final String storageBucket;
  final bool isEncrypted;
  final String? checksum;
  final DateTime uploadedAt;

  // Progress tracking fields
  final FileStatus status;
  final double progress;
  final bool isLocallyAvailable;

  FileModel({
    required this.id,
    required this.name,
    required this.type,
    required this.size,
    required this.extension,
    required this.lockerId,
    this.filePath,
    required this.storageBucket,
    this.isEncrypted = false,
    this.checksum,
    required this.uploadedAt,
    this.status = FileStatus.completed,
    this.progress = 1.0,
    this.isLocallyAvailable = false,
  });

  factory FileModel.fromJson(Map<String, dynamic> json) {
    return FileModel(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      size: json['size'] as int,
      extension: json['extension'] as String,
      lockerId: json['locker_id'] as String,
      filePath: json['file_path'] as String?,
      storageBucket: json['storage_bucket'] as String,
      isEncrypted: json['is_encrypted'] as bool? ?? false,
      checksum: json['checksum'] as String?,
      uploadedAt: DateTime.parse(json['uploaded_at'] as String),
      status: FileStatus.completed,
      progress: 1.0,
      isLocallyAvailable: false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'size': size,
      'extension': extension,
      'locker_id': lockerId,
      'file_path': filePath,
      'storage_bucket': storageBucket,
      'is_encrypted': isEncrypted,
      'checksum': checksum,
      'uploaded_at': uploadedAt.toIso8601String(),
    };
  }

  /// Copy with method for updating progress and status
  FileModel copyWith({
    String? id,
    String? name,
    String? type,
    int? size,
    String? extension,
    String? lockerId,
    String? filePath,
    String? storageBucket,
    bool? isEncrypted,
    String? checksum,
    DateTime? uploadedAt,
    FileStatus? status,
    double? progress,
    bool? isLocallyAvailable,
  }) {
    return FileModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      size: size ?? this.size,
      extension: extension ?? this.extension,
      lockerId: lockerId ?? this.lockerId,
      filePath: filePath ?? this.filePath,
      storageBucket: storageBucket ?? this.storageBucket,
      isEncrypted: isEncrypted ?? this.isEncrypted,
      checksum: checksum ?? this.checksum,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      isLocallyAvailable: isLocallyAvailable ?? this.isLocallyAvailable,
    );
  }

  /// Formatted file size
  String get formattedSize {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) {
      return '${(size / 1024).toStringAsFixed(1)} KB';
    }
    if (size < 1024 * 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  /// Status helpers
  bool get isUploading => status == FileStatus.uploading;
  bool get isDownloading => status == FileStatus.downloading;
  bool get isDeleting => status == FileStatus.deleting;
  bool get isProcessing => isUploading || isDownloading || isDeleting;
  bool get isCompleted => status == FileStatus.completed;
  bool get hasError => status == FileStatus.error;

  /// Can be opened
  bool get canOpen =>
      status == FileStatus.completed &&
          !isProcessing &&
          filePath != null;

  /// Needs download (Web da always true, mobile da cache check)
  bool get needsDownload =>
      !isLocallyAvailable &&
          status == FileStatus.completed &&
          filePath != null;
}

/// File status enum
enum FileStatus {
  uploading,    // Yuklanmoqda
  downloading,  // Yuklab olinmoqda
  deleting,     // O'chirilmoqda
  completed,    // Tayyor
  error,        // Xatolik
}

/// Extension for FileStatus
extension FileStatusExtension on FileStatus {
  String get displayName {
    switch (this) {
      case FileStatus.uploading:
        return 'Yuklanmoqda';
      case FileStatus.downloading:
        return 'Yuklab olinmoqda';
      case FileStatus.deleting:
        return 'O\'chirilmoqda';
      case FileStatus.completed:
        return 'Tayyor';
      case FileStatus.error:
        return 'Xatolik';
    }
  }

  bool get isActive {
    return this == FileStatus.uploading ||
        this == FileStatus.downloading ||
        this == FileStatus.deleting;
  }
}