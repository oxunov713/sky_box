// import 'payment_repository.dart';
//
// export 'payment_repository.dart' show PaymentProvider, PaymentStatus, PaymentResult;
//
// class PaymentService {
//   final PaymentRepository _repository;
//
//   const PaymentService(this._repository);
//
//   /// To'lovni boshlash
//   Future<PaymentResult> processPayment({
//     required PaymentProvider provider,
//     required double amount,
//     required String lockerId,
//     required String phoneNumber,
//     required String userFullName,
//     String? promoCode,
//   }) async {
//     print('═══════════════════════════════════════════════');
//     print('💳 PAYMENT SERVICE - PROCESS PAYMENT');
//     print('═══════════════════════════════════════════════');
//     print('   Provider: ${provider.name}');
//     print('   Amount: $amount so\'m');
//     print('   Locker: $lockerId');
//     print('   User: $userFullName');
//     print('   Phone: $phoneNumber');
//     print('   Promo: ${promoCode ?? "none"}');
//
//     return await _repository.initiatePayment(
//       provider: provider,
//       lockerId: lockerId,
//       amount: amount,
//       phoneNumber: phoneNumber,
//       fullName: userFullName,
//       promoCode: promoCode,
//     );
//   }
//
//   /// To'lov URL'ni ochish
//   Future<bool> openPaymentUrl(String paymentUrl) async {
//     return await _repository.openPaymentUrl(paymentUrl);
//   }
//
//   /// To'lov statusini tekshirish
//   Future<PaymentStatus> checkPaymentStatus(String orderId) async {
//     return await _repository.checkPaymentStatus(orderId);
//   }
//
//   /// Transactionni bekor qilish
//   Future<bool> cancelTransaction(String orderId) async {
//     return await _repository.cancelTransaction(orderId);
//   }
// }