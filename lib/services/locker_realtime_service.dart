import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/locker_model.dart';

/// Locker o'zgarishlarini real-time kuzatuvchi service
class LockerRealtimeService {
  final SupabaseClient _client;

  RealtimeChannel? _channel;
  final _controller = StreamController<LockerChangeEvent>.broadcast();

  /// O'zgarishlarni tinglash uchun stream
  Stream<LockerChangeEvent> get onLockerChange => _controller.stream;

  LockerRealtimeService(this._client);

  /// Realtime subscription boshlash
  void subscribe() {
    // Avvalgi subscription'ni tozalash
    unsubscribe();

    _channel = _client
        .channel('lockers_changes')
        .onPostgresChanges(
      event: PostgresChangeEvent.all, // INSERT, UPDATE, DELETE
      schema: 'public',
      table: 'lockers',
      callback: (payload) {
        _handleChange(payload);
      },
    )
        .subscribe();
  }

  void _handleChange(PostgresChangePayload payload) {
    try {
      final eventType = _mapEventType(payload.eventType);

      LockerModel? locker;
      String? lockerId;

      if (payload.eventType == PostgresChangeEvent.delete) {
        // DELETE da faqat old_record bor
        lockerId = payload.oldRecord['id']?.toString();
      } else {
        // INSERT, UPDATE da new_record bor
        if (payload.newRecord.isNotEmpty) {
          locker = LockerModel.fromJson(payload.newRecord);
          lockerId = locker.id;
        }
      }

      if (lockerId != null) {
        _controller.add(LockerChangeEvent(
          type: eventType,
          locker: locker,
          lockerId: lockerId,
        ));
      }
    } catch (e) {
      print('Realtime parse error: $e');
    }
  }

  ChangeType _mapEventType(PostgresChangeEvent event) {
    switch (event) {
      case PostgresChangeEvent.insert:
        return ChangeType.insert;
      case PostgresChangeEvent.update:
        return ChangeType.update;
      case PostgresChangeEvent.delete:
        return ChangeType.delete;
      default:
        return ChangeType.update;
    }
  }

  /// Subscription to'xtatish
  void unsubscribe() {
    _channel?.unsubscribe();
    _channel = null;
  }

  /// Service'ni to'liq yopish
  void dispose() {
    unsubscribe();
    _controller.close();
  }
}

/// O'zgarish event modeli
class LockerChangeEvent {
  final ChangeType type;
  final LockerModel? locker;
  final String lockerId;

  LockerChangeEvent({
    required this.type,
    this.locker,
    required this.lockerId,
  });
}

enum ChangeType { insert, update, delete }