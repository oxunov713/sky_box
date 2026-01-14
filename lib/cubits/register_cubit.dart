import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:universal_html/html.dart' as html;
import 'package:universal_html/universal_html.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/locker_model.dart';
import '../services/supabase_api_service.dart';
import '../services/payment_repository.dart';

// ============================================
// STATES
// ============================================

abstract class RegisterState extends Equatable {
  @override
  List<Object?> get props => [];
}

class RegisterInitial extends RegisterState {
  final PaymentProvider? selectedPaymentProvider;

  RegisterInitial({this.selectedPaymentProvider});

  @override
  List<Object?> get props => [selectedPaymentProvider];
}

class RegisterLoading extends RegisterState {}

class RegisterValidatingPromo extends RegisterState {}

class RegisterPromoValidated extends RegisterState {
  final double discountedPrice;
  final bool isFree;
  final String promoCode;

  RegisterPromoValidated({
    required this.discountedPrice,
    required this.isFree,
    required this.promoCode,
  });

  @override
  List<Object?> get props => [discountedPrice, isFree, promoCode];
}

class RegisterPromoInvalid extends RegisterState {
  final String? errorMessage;

  RegisterPromoInvalid({this.errorMessage});

  @override
  List<Object?> get props => [errorMessage];
}

class RegisterPaymentProcessing extends RegisterState {
  final PaymentProvider provider;
  final String paymentUrl;
  final String orderId;
  final String transactionId;

  RegisterPaymentProcessing({
    required this.provider,
    required this.paymentUrl,
    required this.orderId,
    required this.transactionId,
  });

  @override
  List<Object?> get props => [provider, paymentUrl, orderId, transactionId];
}

class RegisterPaymentPolling extends RegisterState {
  final String orderId;
  final PaymentStatus currentStatus;

  RegisterPaymentPolling({required this.orderId, required this.currentStatus});

  @override
  List<Object?> get props => [orderId, currentStatus];
}

class RegisterSuccess extends RegisterState {
  final String lockerId;
  final String message;

  RegisterSuccess(this.lockerId, {this.message = 'Muvaffaqiyatli!'});

  @override
  List<Object?> get props => [lockerId, message];
}

class RegisterError extends RegisterState {
  final String message;

  RegisterError(this.message);

  @override
  List<Object?> get props => [message];
}

class RegisterCancelled extends RegisterState {}

// ============================================
// CUBIT
// ============================================

class RegisterCubit extends Cubit<RegisterState> {
  final SupabaseApiService apiService;
  final PaymentRepository paymentRepository;
  final SupabaseClient supabaseClient;

  String? selectedProfession;
  PaymentProvider? selectedPaymentProvider;
  bool hasValidPromo = false;
  double? discountedPrice;
  String? validatedPromoCode;

  StreamSubscription? _pollSubscription;
  String? _currentOrderId;

  RegisterCubit({
    required this.apiService,
    required this.paymentRepository,
    required this.supabaseClient,
  }) : super(RegisterInitial());

  @override
  Future<void> close() {
    _pollSubscription?.cancel();
    return super.close();
  }

  void selectProfession(String profession) {
    selectedProfession = profession;
  }

  void selectPaymentProvider(PaymentProvider provider) {
    print('🎯 Payment provider selected: ${provider.name}');
    selectedPaymentProvider = provider;
    emit(RegisterInitial(selectedPaymentProvider: selectedPaymentProvider));
  }

  // ============================================
  // PROMO CODE VALIDATION
  // ============================================

  Future<void> validatePromoCode(String code, double originalPrice) async {
    if (code.trim().isEmpty || code.length < 4) {
      hasValidPromo = false;
      discountedPrice = null;
      validatedPromoCode = null;
      emit(
        RegisterPromoInvalid(
          errorMessage: 'Promo kod kamida 4 ta belgi bo\'lishi kerak',
        ),
      );
      return;
    }

    emit(RegisterValidatingPromo());

    try {
      final response = await supabaseClient
          .from('promo_codes')
          .select()
          .eq('code', code.toUpperCase())
          .eq('is_active', true)
          .maybeSingle();

      if (response == null) {
        hasValidPromo = false;
        discountedPrice = null;
        validatedPromoCode = null;
        emit(RegisterPromoInvalid(errorMessage: 'Promo kod topilmadi'));
        return;
      }

      final discountPercent = response['discount_percent'] as int?;
      final isFreePromo = response['is_free'] as bool? ?? false;
      final expiresAt = response['expires_at'] as String?;
      final usageLimit = response['usage_limit'] as int?;
      final usageCount = response['usage_count'] as int? ?? 0;

      // Muddati tekshirish
      if (expiresAt != null) {
        final expiryDate = DateTime.parse(expiresAt);
        if (DateTime.now().isAfter(expiryDate)) {
          hasValidPromo = false;
          discountedPrice = null;
          validatedPromoCode = null;
          emit(RegisterPromoInvalid(errorMessage: 'Promo kod muddati tugagan'));
          return;
        }
      }

      // Limit tekshirish
      if (usageLimit != null && usageCount >= usageLimit) {
        hasValidPromo = false;
        discountedPrice = null;
        validatedPromoCode = null;
        emit(RegisterPromoInvalid(errorMessage: 'Promo kod limiti tugagan'));
        return;
      }

      // Discount hisoblash
      double finalPrice;
      if (isFreePromo) {
        finalPrice = 0.0;
      } else if (discountPercent != null) {
        finalPrice = originalPrice * (1 - discountPercent / 100);
      } else {
        hasValidPromo = false;
        discountedPrice = null;
        validatedPromoCode = null;
        emit(RegisterPromoInvalid(errorMessage: 'Promo kod xato'));
        return;
      }

      // Success
      hasValidPromo = true;
      discountedPrice = finalPrice;
      validatedPromoCode = code.toUpperCase();

      emit(
        RegisterPromoValidated(
          discountedPrice: finalPrice,
          isFree: isFreePromo,
          promoCode: code.toUpperCase(),
        ),
      );

      print('✅ Promo validated: $code, new price: $finalPrice');
    } catch (e) {
      print('❌ Promo validation error: $e');
      hasValidPromo = false;
      discountedPrice = null;
      validatedPromoCode = null;
      emit(RegisterPromoInvalid(errorMessage: 'Xatolik yuz berdi'));
    }
  }

  void clearPromoCode() {
    hasValidPromo = false;
    discountedPrice = null;
    validatedPromoCode = null;
    emit(RegisterInitial());
  }

  // ============================================
  // REGISTRATION SUBMISSION
  // ============================================

  Future<void> submitRegistration({
    required LockerModel locker,
    required String fullName,
    required String phoneNumber,
    required String profession,
    required String password,
    String? promoCode,
  }) async {
    print('═══════════════════════════════════════════════');
    print('📝 SUBMIT REGISTRATION');
    print('═══════════════════════════════════════════════');

    // Validation
    if (fullName.trim().isEmpty) {
      emit(RegisterError('Ism kiritilmagan'));
      return;
    }

    if (phoneNumber.replaceAll(RegExp(r'[^\d]'), '').length < 12) {
      emit(RegisterError('Telefon raqam noto\'g\'ri'));
      return;
    }

    if (password.length < 4) {
      emit(RegisterError('Parol kamida 6 ta belgidan iborat bo\'lishi kerak'));
      return;
    }

    final isFreePromo = hasValidPromo && discountedPrice == 0.0;

    if (!isFreePromo && selectedPaymentProvider == null) {
      emit(RegisterError("To'lov usulini tanlang"));
      return;
    }

    emit(RegisterLoading());

    try {
      // ============================================
      // CASE 1: BEPUL PROMO
      // ============================================
      if (isFreePromo) {
        print('🎁 FREE PROMO - Registering directly without payment...');

        await _registerLocker(
          locker: locker,
          fullName: fullName,
          phoneNumber: phoneNumber,
          profession: profession,
          password: password,
        );
        return;
      }

      // ============================================
      // CASE 2: TO'LOV KERAK
      // ============================================
      final finalAmount = discountedPrice ?? locker.price;

      print('💳 PAYMENT REQUIRED');
      print('   Amount: $finalAmount so\'m');
      print('   Provider: ${selectedPaymentProvider!.name}');

      final paymentResult = await paymentRepository.initiatePayment(
        provider: selectedPaymentProvider!,
        lockerId: locker.id,
        amount: finalAmount,
        phoneNumber: phoneNumber,
        fullName: fullName,
        promoCode: validatedPromoCode,
      );

      if (!paymentResult.success) {
        emit(
          RegisterError(paymentResult.errorMessage ?? 'To\'lov amalga oshmadi'),
        );
        return;
      }

      // Payment URL mavjud
      if (paymentResult.paymentUrl != null) {
        _currentOrderId = paymentResult.orderId;

        print('🌐 Opening payment URL...');
        emit(
          RegisterPaymentProcessing(
            provider: selectedPaymentProvider!,
            paymentUrl: paymentResult.paymentUrl!,
            orderId: paymentResult.orderId!,
            transactionId: paymentResult.transactionId!,
          ),
        );

        // URL ni ochish
        await _openPaymentUrl(paymentResult.paymentUrl!);

        // Polling boshlash (Click uchun)
        if (selectedPaymentProvider == PaymentProvider.click) {
          _startPaymentPolling(
            orderId: paymentResult.orderId!,
            locker: locker,
            fullName: fullName,
            phoneNumber: phoneNumber,
            profession: profession,
            password: password,
          );
        }
      }
    } catch (e, stackTrace) {
      print('❌ Registration error: $e');
      print('Stack trace: $stackTrace');
      emit(RegisterError('Xatolik yuz berdi. Qaytadan urinib ko\'ring.'));
    }
  }

  // ============================================
  // PAYMENT POLLING (for Click)
  // ============================================

  void _startPaymentPolling({
    required String orderId,
    required LockerModel locker,
    required String fullName,
    required String phoneNumber,
    required String profession,
    required String password,
  }) {
    print('🔄 STARTING PAYMENT POLLING');
    print('   Order ID: $orderId');

    _pollSubscription?.cancel();

    _pollSubscription = paymentRepository
        .pollPaymentStatus(
          orderId,
          interval: const Duration(seconds: 3),
          timeout: const Duration(minutes: 10),
        )
        .listen(
          (status) async {
            print('📊 Poll status: ${status.name}');

            emit(
              RegisterPaymentPolling(orderId: orderId, currentStatus: status),
            );

            if (status == PaymentStatus.completed) {
              print('✅ PAYMENT COMPLETED!');
              _pollSubscription?.cancel();

              // Javonni rasmiylashtirish
              await _registerLocker(
                locker: locker,
                fullName: fullName,
                phoneNumber: phoneNumber,
                profession: profession,
                password: password,
                orderId: orderId,
              );
            } else if (status == PaymentStatus.failed ||
                status == PaymentStatus.cancelled) {
              print('❌ PAYMENT FAILED/CANCELLED');
              _pollSubscription?.cancel();
              emit(RegisterError('To\'lov muvaffaqiyatsiz'));
            }
          },
          onError: (error) {
            print('❌ Polling error: $error');
            _pollSubscription?.cancel();
            emit(RegisterError('To\'lov holatini tekshirishda xatolik'));
          },
        );
  }

  // ============================================
  // CANCEL PAYMENT
  // ============================================

  Future<void> cancelPayment() async {
    print('🚫 CANCEL PAYMENT REQUESTED');

    if (_currentOrderId == null) {
      print('⚠️ No active order to cancel');
      return;
    }

    try {
      final success = await paymentRepository.cancelPayment(_currentOrderId!);

      if (success) {
        _pollSubscription?.cancel();
        _currentOrderId = null;
        emit(RegisterCancelled());
        print('✅ Payment cancelled');
      } else {
        print('⚠️ Failed to cancel payment');
      }
    } catch (e) {
      print('❌ Cancel error: $e');
    }
  }

  // ============================================
  // REGISTER LOCKER
  // ============================================

  Future<void> _registerLocker({
    required LockerModel locker,
    required String fullName,
    required String phoneNumber,
    required String profession,
    required String password,
    String? orderId,
  }) async {
    try {
      print('📝 Registering locker...');

      final result = await apiService.rentLocker(
        lockerId: locker.id,
        fullName: fullName,
        phoneNumber: phoneNumber,
        profession: profession,
        rentalMonths: 1,
        password: password,
        capacityGb: locker.capacityGb,
      );

      if (result['success'] == true) {
        // Promo usage
        if (validatedPromoCode != null) {
          await _incrementPromoUsage(validatedPromoCode!);
        }

        // Payment history
        if (orderId != null && selectedPaymentProvider != null) {
          await paymentRepository.savePaymentHistory(
            lockerId: locker.id,
            orderId: orderId,
            amount: discountedPrice ?? locker.price,
            provider: selectedPaymentProvider!,
          );
        }

        print('✅ Registration completed successfully!');
        emit(
          RegisterSuccess(
            locker.id,
            message: '🎉 Javon muvaffaqiyatli olingan!',
          ),
        );
      } else {
        emit(RegisterError(result['message'] ?? 'Xatolik yuz berdi'));
      }
    } catch (e) {
      print('❌ Register locker error: $e');
      emit(RegisterError('Javonni rasmiylashtrishda xatolik'));
    }
  }

  // ============================================
  // HELPERS
  // ============================================
  Future<void> _openPaymentUrl(String url) async {
    try {
      print('🌐 Opening payment URL: $url');
      final uri = Uri.parse(url);

      // ============================================
      // WEB PLATFORM (Flutter Web - Netlify)
      // ============================================
      if (kIsWeb) {
        // User agent tekshirish
        final userAgent = html.window.navigator.userAgent.toLowerCase();
        final isIOS = userAgent.contains('iphone') ||
            userAgent.contains('ipad') ||
            userAgent.contains('ipod');
        final isSafari = userAgent.contains('safari') && !userAgent.contains('chrome');

        print('📱 Platform: ${isIOS ? "iOS" : "Other"}');
        print('🌐 Browser: ${isSafari ? "Safari" : "Other"}');

        if (isIOS || isSafari) {
          // iOS Safari yoki Safari browser uchun
          // window.open ishlamaydi, shuning uchun location.assign ishlatamiz
          html.window.location.assign(url);
          print('✅ iOS/Safari: Using location.assign()');
        } else {
          // Chrome, Firefox va boshqa browserlar uchun
          final newWindow = html.window.open(url, '_blank');

          if (newWindow == null || newWindow.closed == true) {
            // Popup blocker faol bo'lsa, location.assign ishlatamiz
            print('⚠️ Popup blocked, using location.assign()');
            html.window.location.assign(url);
          } else {
            print('✅ Desktop: Opened in new tab');
          }
        }
        return;
      }

      // ============================================
      // MOBILE APP PLATFORM (iOS/Android App)
      // ============================================

      // URL ochish mumkinligini tekshirish
      final canOpen = await canLaunchUrl(uri);

      if (!canOpen) {
        print('❌ Cannot launch URL');
        emit(RegisterError('To\'lov sahifasini ochib bo\'lmadi'));
        return;
      }

      // URL ni tashqi browserda ochish
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (launched) {
        print('✅ Mobile App: Payment URL opened in external browser');
      } else {
        print('❌ Failed to launch URL');
        emit(RegisterError('To\'lov sahifasini ochib bo\'lmadi'));
      }

    } catch (e, stackTrace) {
      print('❌ Open URL error: $e');
      print('Stack: $stackTrace');
      emit(RegisterError('To\'lov sahifasini ochishda xatolik'));
    }
  }

  Future<void> _incrementPromoUsage(String promoCode) async {
    try {
      await supabaseClient.rpc(
        'increment_promo_usage',
        params: {'promo_code_param': promoCode},
      );
      print('✅ Promo usage incremented: $promoCode');
    } catch (e) {
      print('⚠️ Failed to increment promo: $e');
    }
  }
}
