// lib/cubits/storage_upgrade_cubit.dart

import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/storage_plan_model.dart';
import '../services/storage_plan_service.dart';
import '../services/payment_repository.dart';

// ============================================
// STATES
// ============================================

abstract class StorageUpgradeState extends Equatable {
  @override
  List<Object?> get props => [];
}

class StorageUpgradeInitial extends StorageUpgradeState {}

class StorageUpgradeLoading extends StorageUpgradeState {}

class StoragePlansLoaded extends StorageUpgradeState {
  final List<StoragePlanModel> plans;
  final StoragePlanModel? currentPlan;

  StoragePlansLoaded(this.plans, {this.currentPlan});

  @override
  List<Object?> get props => [plans, currentPlan];
}

class StorageUpgradePaymentProcessing extends StorageUpgradeState {
  final StoragePlanModel selectedPlan;
  final String paymentUrl;
  final String orderId;
  final String transactionId;

  StorageUpgradePaymentProcessing({
    required this.selectedPlan,
    required this.paymentUrl,
    required this.orderId,
    required this.transactionId,
  });

  @override
  List<Object?> get props => [selectedPlan, paymentUrl, orderId, transactionId];
}

class StorageUpgradePaymentPolling extends StorageUpgradeState {
  final String orderId;
  final PaymentStatus currentStatus;
  final StoragePlanModel selectedPlan;

  StorageUpgradePaymentPolling({
    required this.orderId,
    required this.currentStatus,
    required this.selectedPlan,
  });

  @override
  List<Object?> get props => [orderId, currentStatus, selectedPlan];
}

class StorageUpgradeProcessing extends StorageUpgradeState {
  final StoragePlanModel selectedPlan;
  final double progress;

  StorageUpgradeProcessing(this.selectedPlan, this.progress);

  @override
  List<Object?> get props => [selectedPlan, progress];
}

class StorageUpgradeSuccess extends StorageUpgradeState {
  final StoragePlanModel upgradedPlan;
  final String message;

  StorageUpgradeSuccess(this.upgradedPlan, this.message);

  @override
  List<Object?> get props => [upgradedPlan, message];
}

class StorageUpgradeError extends StorageUpgradeState {
  final String message;

  StorageUpgradeError(this.message);

  @override
  List<Object?> get props => [message];
}

class StorageUpgradeCancelled extends StorageUpgradeState {}

// ============================================
// CUBIT
// ============================================

class StorageUpgradeCubit extends Cubit<StorageUpgradeState> {
  final StoragePlanService _planService;
  final PaymentRepository _paymentRepository;

  StreamSubscription? _pollSubscription;
  String? _currentOrderId;

  StorageUpgradeCubit({
    required StoragePlanService planService,
    required PaymentRepository paymentRepository,
  })  : _planService = planService,
        _paymentRepository = paymentRepository,
        super(StorageUpgradeInitial());

  @override
  Future<void> close() {
    _pollSubscription?.cancel();
    return super.close();
  }

  // ============================================
  // LOAD PLANS
  // ============================================

  Future<void> loadPlans({String? currentLockerId}) async {
    try {
      emit(StorageUpgradeLoading());

      // Get all plans
      final plans = await _planService.getAllPlans();

      if (plans.isEmpty) {
        emit(StorageUpgradeError('Rejalar topilmadi'));
        return;
      }

      // Get current plan if locker ID provided
      StoragePlanModel? currentPlan;
      if (currentLockerId != null) {
        try {
          currentPlan = await _planService.getLockerCurrentPlan(currentLockerId);
        } catch (e) {
          print('⚠️ Could not fetch current plan: $e');
        }
      }

      emit(StoragePlansLoaded(plans, currentPlan: currentPlan));
    } catch (e) {
      print('❌ Error loading plans: $e');
      emit(StorageUpgradeError('Rejalarni yuklashda xatolik: ${e.toString()}'));
    }
  }

  // ============================================
  // UPGRADE WITH PAYMENT
  // ============================================

  Future<void> upgradePlanWithPayment({
    required String lockerId,
    required StoragePlanModel plan,
     String? phoneNumber,
     String? fullName,
  }) async {
    print('═══════════════════════════════════════════════');
    print('💾 STORAGE UPGRADE WITH PAYMENT');
    print('═══════════════════════════════════════════════');
    print('   Locker ID: $lockerId');
    print('   Plan: ${plan.name} (${plan.storageCapacityGb} GB)');
    print('   Price: ${plan.priceMonthly} so\'m');

    // Free plan - to'lovsiz upgrade
    if (plan.isFree) {
      await _upgradeToFreePlan(lockerId: lockerId, plan: plan);
      return;
    }

    try {
      emit(StorageUpgradeLoading());

      // Click orqali to'lov boshlash
      final paymentResult = await _paymentRepository.initiatePayment(
        provider: PaymentProvider.click,
        lockerId: lockerId,
        amount: plan.priceMonthly,
        phoneNumber: phoneNumber,
        fullName: fullName,
      );

      if (!paymentResult.success) {
        emit(StorageUpgradeError(
          paymentResult.errorMessage ?? 'To\'lov amalga oshmadi',
        ));
        return;
      }

      if (paymentResult.paymentUrl != null) {
        _currentOrderId = paymentResult.orderId;

        print('🌐 Opening Click payment URL...');
        emit(StorageUpgradePaymentProcessing(
          selectedPlan: plan,
          paymentUrl: paymentResult.paymentUrl!,
          orderId: paymentResult.orderId!,
          transactionId: paymentResult.transactionId!,
        ));

        // Polling boshlash
        _startPaymentPolling(
          orderId: paymentResult.orderId!,
          lockerId: lockerId,
          plan: plan,
        );
      }
    } catch (e, stackTrace) {
      print('❌ Storage upgrade payment error: $e');
      print('Stack trace: $stackTrace');
      emit(StorageUpgradeError('Xatolik yuz berdi. Qaytadan urinib ko\'ring.'));
    }
  }

  // ============================================
  // UPGRADE TO FREE PLAN (No payment)
  // ============================================

  Future<void> _upgradeToFreePlan({
    required String lockerId,
    required StoragePlanModel plan,
  }) async {
    try {
      emit(StorageUpgradeProcessing(plan, 0.0));

      // Progress
      for (var i = 1; i <= 5; i++) {
        await Future.delayed(const Duration(milliseconds: 300));
        emit(StorageUpgradeProcessing(plan, i * 0.2));
      }

      // Upgrade storage
      await _planService.upgradeLockerStorage(
        lockerId: lockerId,
        newCapacityGb: plan.storageCapacityGb,
        planId: plan.id,
      );

      print('✅ Free plan activated successfully!');
      emit(StorageUpgradeSuccess(
        plan,
        '🎉 Bepul ${plan.storageCapacityGb} GB reja faollashtirildi!',
      ));
    } catch (e) {
      print('❌ Free plan activation error: $e');
      emit(StorageUpgradeError('Rejani faollashtrishda xatolik: ${e.toString()}'));
    }
  }

  // ============================================
  // PAYMENT POLLING
  // ============================================

  void _startPaymentPolling({
    required String orderId,
    required String lockerId,
    required StoragePlanModel plan,
  }) {
    print('🔄 STARTING PAYMENT POLLING');
    print('   Order ID: $orderId');

    _pollSubscription?.cancel();

    _pollSubscription = _paymentRepository
        .pollPaymentStatus(
      orderId,
      interval: const Duration(seconds: 3),
      timeout: const Duration(minutes: 10),
    )
        .listen(
          (status) async {
        print('📊 Poll status: ${status.name}');

        emit(StorageUpgradePaymentPolling(
          orderId: orderId,
          currentStatus: status,
          selectedPlan: plan,
        ));

        if (status == PaymentStatus.completed) {
          print('✅ PAYMENT COMPLETED! Upgrading storage...');
          _pollSubscription?.cancel();

          await _upgradeStorageAfterPayment(
            lockerId: lockerId,
            plan: plan,
            orderId: orderId,
          );
        } else if (status == PaymentStatus.failed ||
            status == PaymentStatus.cancelled) {
          print('❌ PAYMENT FAILED/CANCELLED');
          _pollSubscription?.cancel();
          emit(StorageUpgradeError('To\'lov muvaffaqiyatsiz'));
        }
      },
      onError: (error) {
        print('❌ Polling error: $error');
        _pollSubscription?.cancel();
        emit(StorageUpgradeError('To\'lov holatini tekshirishda xatolik'));
      },
    );
  }

  // ============================================
  // UPGRADE STORAGE AFTER PAYMENT
  // ============================================

  Future<void> _upgradeStorageAfterPayment({
    required String lockerId,
    required StoragePlanModel plan,
    required String orderId,
  }) async {
    try {
      emit(StorageUpgradeProcessing(plan, 0.0));

      // Progress
      for (var i = 1; i <= 5; i++) {
        await Future.delayed(const Duration(milliseconds: 400));
        emit(StorageUpgradeProcessing(plan, i * 0.2));
      }

      // Upgrade storage via function
      await _planService.upgradeLockerStorage(
        lockerId: lockerId,
        newCapacityGb: plan.storageCapacityGb,
        planId: plan.id,
        paymentProvider: 'click',
        transactionId: orderId,
        amountPaid: plan.priceMonthly,
      );

      print('✅ Storage upgraded successfully!');
      emit(StorageUpgradeSuccess(
        plan,
        '🎉 ${plan.name} rejasiga o\'tdingiz! (${plan.storageCapacityGb} GB)',
      ));
    } catch (e) {
      print('❌ Storage upgrade error: $e');
      emit(StorageUpgradeError('Xotirani yangilashda xatolik: ${e.toString()}'));
    }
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
      final success = await _paymentRepository.cancelPayment(_currentOrderId!);

      if (success) {
        _pollSubscription?.cancel();
        _currentOrderId = null;
        emit(StorageUpgradeCancelled());
        print('✅ Payment cancelled');
      } else {
        print('⚠️ Failed to cancel payment');
      }
    } catch (e) {
      print('❌ Cancel error: $e');
    }
  }

  // ============================================
  // RESET
  // ============================================

  void reset() {
    _pollSubscription?.cancel();
    _currentOrderId = null;
    emit(StorageUpgradeInitial());
  }
}