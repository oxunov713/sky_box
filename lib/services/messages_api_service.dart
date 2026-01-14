// services/messages_api_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';

class MessagesApiService {
  final SupabaseClient _client = Supabase.instance.client;

  // Pagination uchun
  static const int messagesPerPage = 50;

  // ============================================
  // LOGGER METHODS
  // ============================================

  void _logInfo(String method, String message) {
    print('✅ [$method] $message');
  }

  void _logError(String method, String message, {dynamic error}) {
    print('❌ [$method] $error');
  }

  void _logSuccess(String method, String message) {
    print('🎉 [$method] $message');
  }

  // ============================================
  // SEND MESSAGE WITH REPLY SUPPORT
  // ============================================

  Future<String> sendMessage({
    required String message,
    required String senderType,
    String? lockerNumber,
    String? senderName,
    String? senderContact,
    String? replyToMessageId,
  }) async {
    const method = 'sendMessage';
    try {
      _logInfo(method, 'Sending message: $senderType');

      if (message.trim().isEmpty) {
        throw Exception('Xabar bo\'sh bo\'lishi mumkin emas');
      }

      if (message.length > 1000) {
        throw Exception('Xabar 1000 ta belgidan oshmasligi kerak');
      }

      final response = await _client.from('messages').insert({
        'message': message.trim(),
        'sender_type': senderType,
        'locker_number': lockerNumber ?? 'anonymous',
        'sender_name': senderName,
        'sender_contact': senderContact,
        'reply_to_message_id': replyToMessageId,
        'is_read': false,
        'status': 'sent',
        'created_at': DateTime.now().toIso8601String(),
      }).select().single();

      _logSuccess(method, 'Message sent: ${response['id']}');
      return response['id'] as String;
    } catch (e) {
      _logError(method, 'Failed to send message', error: e);
      rethrow;
    }
  }

  // ============================================
  // GET MESSAGES WITH PAGINATION
  // ============================================

  Future<List<Map<String, dynamic>>> getMessages({
    String? lockerNumber,
    int offset = 0,
    int limit = messagesPerPage,
  }) async {
    const method = 'getMessages';
    try {
      _logInfo(method, 'Fetching messages (offset: $offset, limit: $limit)');

      var query = _client.from('messages').select('*');

      if (lockerNumber != null) {
        query = query.eq('locker_number', lockerNumber);
      }

      final data = await query
          .eq('is_deleted', false)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      _logSuccess(method, 'Fetched ${data.length} messages');
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      _logError(method, 'Failed to fetch messages', error: e);
      return [];
    }
  }

  // ============================================
  // GET LAST MESSAGES FOR CHAT LIST
  // ============================================

  Future<List<Map<String, dynamic>>> getLastMessages() async {
    const method = 'getLastMessages';
    try {
      _logInfo(method, 'Fetching last messages');

      final data = await _client
          .from('messages')
          .select('*')
          .eq('is_deleted', false)
          .order('created_at', ascending: false)
          .limit(100);

      _logSuccess(method, 'Fetched ${data.length} messages');
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      _logError(method, 'Failed to fetch last messages', error: e);
      return [];
    }
  }

  // ============================================
  // MESSAGE ACTIONS
  // ============================================

  Future<void> deleteMessage(String messageId, {bool forEveryone = false}) async {
    const method = 'deleteMessage';
    try {
      _logInfo(method, 'Deleting message: $messageId');

      if (forEveryone) {
        // Hard delete
        await _client.from('messages').delete().eq('id', messageId);
      } else {
        // Soft delete
        await _client.from('messages').update({
          'is_deleted': true,
          'deleted_at': DateTime.now().toIso8601String(),
        }).eq('id', messageId);
      }

      _logSuccess(method, 'Message deleted');
    } catch (e) {
      _logError(method, 'Failed to delete message', error: e);
      rethrow;
    }
  }

  /// Admin javob yuborish - yangi message yaratadi
  Future<String> sendReply({
    required String lockerNumber,
    required String reply,
    String? replyToMessageId,
  }) async {
    const method = 'sendReply';
    try {
      _logInfo(method, 'Sending admin reply to: $lockerNumber');

      if (reply.trim().isEmpty) {
        throw Exception('Javob bo\'sh bo\'lishi mumkin emas');
      }

      // Yangi message yaratamiz (admin tomonidan)
      final response = await _client.from('messages').insert({
        'message': reply.trim(),
        'sender_type': 'admin',
        'locker_number': lockerNumber,
        'reply_to_message_id': replyToMessageId,
        'is_read': true, // Admin message avtomatik o'qilgan
        'status': 'sent',
        'created_at': DateTime.now().toIso8601String(),
      }).select().single();

      // Agar biror messagega reply bo'lsa, o'sha messageni o'qilgan qilib belgilaymiz
      if (replyToMessageId != null) {
        await _client.from('messages').update({
          'is_read': true,
          'read_at': DateTime.now().toIso8601String(),
          'status': 'read',
        }).eq('id', replyToMessageId);
      }

      _logSuccess(method, 'Reply sent: ${response['id']}');
      return response['id'] as String;
    } catch (e) {
      _logError(method, 'Failed to send reply', error: e);
      rethrow;
    }
  }

  Future<void> markAsRead(String messageId) async {
    const method = 'markAsRead';
    try {
      await _client.from('messages').update({
        'is_read': true,
        'read_at': DateTime.now().toIso8601String(),
        'status': 'read',
      }).eq('id', messageId);

      _logSuccess(method, 'Marked as read');
    } catch (e) {
      _logError(method, 'Failed to mark as read', error: e);
    }
  }

  Future<void> markAllAsRead(String lockerNumber) async {
    const method = 'markAllAsRead';
    try {
      await _client.from('messages').update({
        'is_read': true,
        'read_at': DateTime.now().toIso8601String(),
        'status': 'read',
      }).eq('locker_number', lockerNumber).eq('is_read', false);

      _logSuccess(method, 'All messages marked as read');
    } catch (e) {
      _logError(method, 'Failed to mark all as read', error: e);
    }
  }

  // ============================================
  // TYPING INDICATOR (OPTIONAL - Database-based)
  // ============================================

  /// Typing indicator (ixtiyoriy)
  /// Agar typing_status table yaratilgan bo'lsa, ishlatish mumkin
  Future<void> sendTypingStatus({
    required String lockerNumber,
    required bool isTyping,
  }) async {
    try {
      if (isTyping) {
        await _client.from('typing_status').upsert({
          'locker_number': lockerNumber,
          'is_typing': true,
          'updated_at': DateTime.now().toIso8601String(),
        }, onConflict: 'locker_number');
      } else {
        await _client
            .from('typing_status')
            .delete()
            .eq('locker_number', lockerNumber);
      }
    } catch (e) {
      // Typing status muhim emas, xatolikni ignore qilish mumkin
      _logError('sendTypingStatus', 'Typing table not found (optional)', error: e);
    }
  }

  // ============================================
  // STATISTICS
  // ============================================

  Future<Map<String, int>> getMessageStatistics() async {
    const method = 'getMessageStatistics';
    try {
      final allMessages = await _client
          .from('messages')
          .select('is_read, reply, is_deleted')
          .eq('is_deleted', false);

      final total = allMessages.length;
      final unread = allMessages.where((m) => m['is_read'] == false).length;
      final replied = allMessages.where((m) => m['reply'] != null).length;

      return {
        'total': total,
        'unread': unread,
        'read': total - unread,
        'replied': replied,
      };
    } catch (e) {
      _logError(method, 'Failed to fetch statistics', error: e);
      return {'total': 0, 'unread': 0, 'read': 0, 'replied': 0};
    }
  }

  // ============================================
  // REALTIME SUBSCRIPTIONS
  // ============================================

  RealtimeChannel subscribeToMessages(
      void Function(PostgresChangePayload) callback,
      ) {
    const method = 'subscribeToMessages';
    try {
      _logInfo(method, 'Subscribing to messages');

      final channel = _client
          .channel('messages_channel')
          .onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'messages',
        callback: callback,
      )
          .subscribe();

      _logSuccess(method, 'Subscribed to messages');
      return channel;
    } catch (e) {
      _logError(method, 'Failed to subscribe', error: e);
      rethrow;
    }
  }

  RealtimeChannel subscribeToTyping({
    required String lockerNumber,
    required void Function(bool isTyping) callback,
  }) {
    try {
      final channel = _client
          .channel('typing_channel_$lockerNumber')
          .onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'typing_status',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'locker_number',
          value: lockerNumber,
        ),
        callback: (payload) {
          if (payload.eventType == PostgresChangeEvent.insert ||
              payload.eventType == PostgresChangeEvent.update) {
            callback(payload.newRecord['is_typing'] == true);
          } else if (payload.eventType == PostgresChangeEvent.delete) {
            callback(false);
          }
        },
      )
          .subscribe();

      return channel;
    } catch (e) {
      _logError('subscribeToTyping', 'Typing table not found (optional)', error: e);
      rethrow;
    }
  }

  Future<void> unsubscribeFromChannel(RealtimeChannel channel) async {
    try {
      await _client.removeChannel(channel);
    } catch (e) {
      _logError('unsubscribe', 'Failed', error: e);
    }
  }
}