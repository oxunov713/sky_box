// models/message_model.dart
class MessageModel {
  final String id;
  final String message;
  final String senderType; // 'anonymous', 'locker', 'user', 'admin'
  final String lockerNumber;
  final String? senderName;
  final String? senderContact;
  final bool isRead;
  final String? replyToMessageId; // Reply qilayotgan message ID
  final DateTime createdAt;
  final DateTime? readAt;

  // Yangi fieldlar
  final MessageStatus status;
  final bool isDeleted;
  final DateTime? deletedAt;

  MessageModel({
    required this.id,
    required this.message,
    required this.senderType,
    required this.lockerNumber,
    this.senderName,
    this.senderContact,
    required this.isRead,
    this.replyToMessageId,
    required this.createdAt,
    this.readAt,
    this.status = MessageStatus.sent,
    this.isDeleted = false,
    this.deletedAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as String,
      message: json['message'] as String,
      senderType: json['sender_type'] as String,
      lockerNumber: json['locker_number'] as String,
      senderName: json['sender_name'] as String?,
      senderContact: json['sender_contact'] as String?,
      isRead: json['is_read'] as bool? ?? false,
      replyToMessageId: json['reply_to_message_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      readAt: json['read_at'] != null
          ? DateTime.parse(json['read_at'] as String).toLocal()
          : null,
      status: MessageStatus.fromString(json['status'] as String? ?? 'sent'),
      isDeleted: json['is_deleted'] as bool? ?? false,
      deletedAt: json['deleted_at'] != null
          ? DateTime.parse(json['deleted_at'] as String).toLocal()
          : null,
    );
  }


  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'message': message,
      'sender_type': senderType,
      'locker_number': lockerNumber,
      'sender_name': senderName,
      'sender_contact': senderContact,
      'is_read': isRead,
      'reply_to_message_id': replyToMessageId,
      'created_at': createdAt.toIso8601String(),
      'read_at': readAt?.toIso8601String(),
      'status': status.toString(),
      'is_deleted': isDeleted,
      'deleted_at': deletedAt?.toIso8601String(),
    };
  }

  MessageModel copyWith({
    String? id,
    String? message,
    String? senderType,
    String? lockerNumber,
    String? senderName,
    String? senderContact,
    bool? isRead,
    String? replyToMessageId,
    DateTime? createdAt,
    DateTime? readAt,
    MessageStatus? status,
    bool? isDeleted,
    DateTime? deletedAt,
  }) {
    return MessageModel(
      id: id ?? this.id,
      message: message ?? this.message,
      senderType: senderType ?? this.senderType,
      lockerNumber: lockerNumber ?? this.lockerNumber,
      senderName: senderName ?? this.senderName,
      senderContact: senderContact ?? this.senderContact,
      isRead: isRead ?? this.isRead,
      replyToMessageId: replyToMessageId ?? this.replyToMessageId,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      status: status ?? this.status,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}

// Message Status Enum
enum MessageStatus {
  sending,
  sent,
  delivered,
  read,
  failed;

  static MessageStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'sending':
        return MessageStatus.sending;
      case 'sent':
        return MessageStatus.sent;
      case 'delivered':
        return MessageStatus.delivered;
      case 'read':
        return MessageStatus.read;
      case 'failed':
        return MessageStatus.failed;
      default:
        return MessageStatus.sent;
    }
  }

  @override
  String toString() {
    switch (this) {
      case MessageStatus.sending:
        return 'sending';
      case MessageStatus.sent:
        return 'sent';
      case MessageStatus.delivered:
        return 'delivered';
      case MessageStatus.read:
        return 'read';
      case MessageStatus.failed:
        return 'failed';
    }
  }
}