import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'click_service.dart';
import 'payme_service.dart';

enum PaymentProvider { click, payme }

enum PaymentStatus {
  pending,
  processing,
  completed,
  failed,
  cancelled,
}

class PaymentResult {
  final bool success;
  final String? paymentUrl;
  final String? orderId;
  final String? transactionId;
  final PaymentStatus? status;
  final String? errorMessage;
  final PaymentProvider? provider;

  PaymentResult({
    required this.success,
    this.paymentUrl,
    this.orderId,
    this.transactionId,
    this.status,
    this.errorMessage,
    this.provider,
  });
}

class PaymentRepository {
  final SupabaseClient _supabase;
  late final ClickService _clickService;
  late final PaymeService _paymeService;

  PaymentRepository(this._supabase) {
    _clickService = ClickService(_supabase);
    _paymeService = PaymeService(_supabase);
  }

  // ============================================
  // UNIFIED PAYMENT INITIATION
  // ============================================

  Future<PaymentResult> initiatePayment({
    required PaymentProvider provider,
    required String lockerId,
    required double amount,
     String? phoneNumber,
     String? fullName,
    String? promoCode,
  }) async {
    print('═══════════════════════════════════════════════');
    print('💳 PAYMENT REPOSITORY: INITIATING PAYMENT');
    print('═══════════════════════════════════════════════');
    print('   Provider: ${provider.name}');
    print('   Amount: $amount so\'m');
    print('   Locker: $lockerId');

    try {
      switch (provider) {
        case PaymentProvider.click:
          return await _clickService.initiatePayment(
            lockerId: lockerId,
            amount: amount,
            phoneNumber: phoneNumber,
            fullName: fullName,
            promoCode: promoCode,
          );

        case PaymentProvider.payme:
          return await _paymeService.initiatePayment(
            lockerId: lockerId,
            amount: amount,
            phoneNumber: phoneNumber,
            fullName: fullName,
            promoCode: promoCode,
          );
      }
    } catch (e) {
      print('❌ Payment initiation error: $e');
      return PaymentResult(
        success: false,
        errorMessage: 'To\'lovni boshlashda xatolik: $e',
      );
    }
  }

  // ============================================
  // CHECK PAYMENT STATUS
  // ============================================

  Future<PaymentStatus> checkPaymentStatus(String orderId) async {
    print('🔍 CHECKING PAYMENT STATUS: $orderId');

    try {
      final response = await _supabase
          .from('payment_transactions')
          .select('status, provider')
          .eq('order_id', orderId)
          .single();

      final statusStr = response['status'] as String;
      final provider = response['provider'] as String;

      print('📊 Status: $statusStr (Provider: $provider)');

      return _parsePaymentStatus(statusStr);
    } catch (e) {
      print('❌ Status check error: $e');
      return PaymentStatus.failed;
    }
  }

  // ============================================
  // POLL PAYMENT STATUS (for Click)
  // ============================================

  Stream<PaymentStatus> pollPaymentStatus(
      String orderId, {
        Duration interval = const Duration(seconds: 3),
        Duration timeout = const Duration(minutes: 10),
      }) async* {
    print('🔄 STARTING PAYMENT POLLING');
    print('   Order ID: $orderId');
    print('   Interval: ${interval.inSeconds}s');
    print('   Timeout: ${timeout.inMinutes}m');

    final startTime = DateTime.now();

    while (DateTime.now().difference(startTime) < timeout) {
      try {
        final status = await checkPaymentStatus(orderId);
        yield status;

        // Terminal states - to'xtatish
        if (status == PaymentStatus.completed ||
            status == PaymentStatus.cancelled ||
            status == PaymentStatus.failed) {
          print('🛑 Terminal state reached: ${status.name}');
          break;
        }

        await Future.delayed(interval);
      } catch (e) {
        print('⚠️ Polling error: $e');
        yield PaymentStatus.failed;
        break;
      }
    }

    // Timeout
    if (DateTime.now().difference(startTime) >= timeout) {
      print('⏰ PAYMENT POLLING TIMEOUT');
      yield PaymentStatus.failed;
    }
  }

  // ============================================
  // CANCEL PAYMENT
  // ============================================

  Future<bool> cancelPayment(String orderId) async {
    print('❌ CANCELLING PAYMENT: $orderId');

    try {
      // Transaction statusini tekshirish
      final response = await _supabase
          .from('payment_transactions')
          .select('status')
          .eq('order_id', orderId)
          .single();

      final currentStatus = response['status'] as String;

      // Faqat pending yoki processing statusdagi to'lovlarni cancel qilish mumkin
      if (currentStatus == 'completed') {
        print('⚠️ Cannot cancel completed payment');
        return false;
      }

      if (currentStatus == 'cancelled') {
        print('ℹ️ Payment already cancelled');
        return true;
      }

      // Cancel qilish
      await _supabase.from('payment_transactions').update({
        'status': 'cancelled',
        'error_message': 'Cancelled by user',
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }).eq('order_id', orderId);

      print('✅ Payment cancelled successfully');
      return true;
    } catch (e) {
      print('❌ Cancel payment error: $e');
      return false;
    }
  }

  // ============================================
  // GET TRANSACTION DETAILS
  // ============================================

  Future<Map<String, dynamic>?> getTransactionDetails(String orderId) async {
    try {
      final response = await _supabase
          .from('payment_transactions')
          .select('*')
          .eq('order_id', orderId)
          .maybeSingle();

      return response;
    } catch (e) {
      print('❌ Get transaction error: $e');
      return null;
    }
  }

  // ============================================
  // SAVE PAYMENT HISTORY
  // ============================================

  Future<void> savePaymentHistory({
    required String lockerId,
    required String orderId,
    required double amount,
    required PaymentProvider provider,
  }) async {
    try {
      await _supabase.from('payment_history').insert({
        'locker_id': lockerId,
        'transaction_id': orderId,
        'amount': amount,
        'provider': provider.name,
        'status': 'completed',
        'completed_at': DateTime.now().toUtc().toIso8601String(),
      });

      print('✅ Payment history saved');
    } catch (e) {
      print('⚠️ Failed to save payment history: $e');
    }
  }

  // ============================================
  // HELPERS
  // ============================================

  PaymentStatus _parsePaymentStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return PaymentStatus.pending;
      case 'processing':
        return PaymentStatus.processing;
      case 'completed':
        return PaymentStatus.completed;
      case 'failed':
        return PaymentStatus.failed;
      case 'cancelled':
        return PaymentStatus.cancelled;
      default:
        return PaymentStatus.failed;
    }
  }
}