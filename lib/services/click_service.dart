import 'package:supabase_flutter/supabase_flutter.dart';
import 'payment_repository.dart';

class ClickService {
  final SupabaseClient _supabase;

  ClickService(this._supabase);

  static const String merchantId = '51057';
  static const String serviceId = '88660';

  // ============================================
  // INITIATE CLICK PAYMENT
  // ============================================

  Future<PaymentResult> initiatePayment({
    required String lockerId,
    required double amount,
     String? phoneNumber,
     String? fullName,
    String? promoCode,
  }) async {
    print('🟢 CLICK SERVICE: INITIATING PAYMENT');
    print('   Amount: $amount so\'m');

    try {
      final orderId = DateTime.now().millisecondsSinceEpoch.toString();

      // 1️⃣ Database ga transaction yaratish
      final response = await _supabase.from('payment_transactions').insert({
        'order_id': orderId,
        'locker_id': lockerId,
        'provider': 'click',
        'amount': amount,
        'status': 'pending',
        'phone_number': phoneNumber,
        'full_name': fullName,
        'promo_code': promoCode,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      }).select().single();

      // 2️⃣ Click URL yaratish
      final clickUrl = _buildClickUrl(orderId, amount);

      // 3️⃣ URL ni bazaga saqlash
      await _supabase
          .from('payment_transactions')
          .update({'payment_url': clickUrl})
          .eq('id', response['id']);

      print('✅ Click payment URL created');
      print('   URL: $clickUrl');

      return PaymentResult(
        success: true,
        paymentUrl: clickUrl,
        orderId: orderId,
        transactionId: response['id'] as String,
        provider: PaymentProvider.click,
        status: PaymentStatus.pending,
      );
    } catch (e) {
      print('❌ Click payment error: $e');
      return PaymentResult(
        success: false,
        errorMessage: 'Click to\'lovini boshlashda xatolik: $e',
      );
    }
  }

  // ============================================
  // BUILD CLICK URL
  // ============================================

  String _buildClickUrl(String orderId, double amount) {
    // Click URL parametrlari
    final params = {
      'service_id': serviceId,
      'merchant_id': merchantId,
      'amount': amount.toStringAsFixed(2), // So'm formatida
      'transaction_param': orderId,
      'return_url': 'myapp://payment-result', // Deep link
    };

    final uri = Uri.parse('https://my.click.uz/services/pay')
        .replace(queryParameters: params);

    return uri.toString();
  }

  // ============================================
  // CHECK PAYMENT STATUS
  // ============================================

  Future<PaymentStatus> checkPaymentStatus(String orderId) async {
    print('🔍 CLICK: Checking payment status: $orderId');

    try {
      final response = await _supabase
          .from('payment_transactions')
          .select('status')
          .eq('order_id', orderId)
          .eq('provider', 'click')
          .single();

      final status = response['status'] as String;
      print('📊 Click status: $status');

      return _parseStatus(status);
    } catch (e) {
      print('❌ Click status check error: $e');
      return PaymentStatus.failed;
    }
  }

  // ============================================
  // HELPER
  // ============================================

  PaymentStatus _parseStatus(String status) {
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