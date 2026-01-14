  import 'dart:convert';
  import 'package:supabase_flutter/supabase_flutter.dart';
  import 'payment_repository.dart';

  class PaymeService {
    final SupabaseClient _supabase;

    PaymeService(this._supabase);

    static const String merchantId = '6927ec2f4d88ce7417bab812'; // TODO: Real ID

    // ============================================
    // INITIATE PAYME PAYMENT
    // ============================================

    Future<PaymentResult> initiatePayment({
      required String lockerId,
      required double amount,
       String? phoneNumber,
       String? fullName,
      String? promoCode,
    }) async {
      print('🔵 PAYME SERVICE: INITIATING PAYMENT');
      print('   Amount: $amount so\'m');

      try {
        final orderId = DateTime.now().millisecondsSinceEpoch.toString();

        // 1️⃣ Database ga transaction yaratish
        final response = await _supabase.from('payment_transactions').insert({
          'order_id': orderId,
          'locker_id': lockerId,
          'provider': 'payme',
          'amount': amount,
          'status': 'pending',
          'phone_number': phoneNumber,
          'full_name': fullName,
          'promo_code': promoCode,
          'created_at': DateTime.now().toUtc().toIso8601String(),
        }).select().single();

        // 2️⃣ Payme URL yaratish
        final paymeUrl = _buildPaymeUrl(orderId, amount);

        // 3️⃣ URL ni bazaga saqlash
        await _supabase
            .from('payment_transactions')
            .update({'payment_url': paymeUrl})
            .eq('id', response['id']);

        print('✅ Payme payment URL created');
        print('   URL: $paymeUrl');

        return PaymentResult(
          success: true,
          paymentUrl: paymeUrl,
          orderId: orderId,
          transactionId: response['id'] as String,
          provider: PaymentProvider.payme,
          status: PaymentStatus.pending,
        );
      } catch (e) {
        print('❌ Payme payment error: $e');
        return PaymentResult(
          success: false,
          errorMessage: 'Payme to\'lovini boshlashda xatolik: $e',
        );
      }
    }

    // ============================================
    // BUILD PAYME URL
    // ============================================

    String _buildPaymeUrl(String orderId, double amount) {
      // Amount ni tiyinga aylantirish (Payme tiyin bilan ishlaydi)
      final amountInTiyin = (amount * 100).toInt();

      // Account parametri
      final accountParams = {
        'order_id': orderId,
      };

      final accountJson = jsonEncode(accountParams);
      final accountBase64 = base64Encode(utf8.encode(accountJson));

      // Payme URL
      final uri = Uri.parse('https://checkout.paycom.uz/$merchantId').replace(
        queryParameters: {
          'amount': amountInTiyin.toString(),
          'account': accountBase64,
        },
      );

      return uri.toString();
    }

    // ============================================
    // CHECK PAYMENT STATUS
    // ============================================

    Future<PaymentStatus> checkPaymentStatus(String orderId) async {
      print('🔍 PAYME: Checking payment status: $orderId');

      try {
        final response = await _supabase
            .from('payment_transactions')
            .select('status')
            .eq('order_id', orderId)
            .eq('provider', 'payme')
            .single();

        final status = response['status'] as String;
        print('📊 Payme status: $status');

        return _parseStatus(status);
      } catch (e) {
        print('❌ Payme status check error: $e');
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