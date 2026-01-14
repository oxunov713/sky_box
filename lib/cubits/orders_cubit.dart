import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/order_model.dart';
import '../services/orders_api_service.dart';

// ============================================
// ORDERS STATE
// ============================================
abstract class OrdersState extends Equatable {
  const OrdersState();

  @override
  List<Object?> get props => [];
}

class OrdersInitial extends OrdersState {}

class OrdersLoading extends OrdersState {}

class OrdersLoaded extends OrdersState {
  final List<OrderModel> orders;

  const OrdersLoaded({required this.orders});

  @override
  List<Object?> get props => [orders];
}

class OrdersError extends OrdersState {
  final String message;

  const OrdersError(this.message);

  @override
  List<Object?> get props => [message];
}

// ============================================
// ORDERS CUBIT
// ============================================
class OrdersCubit extends Cubit<OrdersState> {
  final OrdersApiService _apiService;
  RealtimeChannel? _ordersSubscription;
  Timer? _countdownTimer;

  OrdersCubit(this._apiService) : super(OrdersInitial());

  Future<void> loadOrders() async {
    try {
      emit(OrdersLoading());
      final orders = await _apiService.getAllOrders();
      emit(OrdersLoaded(orders: orders));
      _startCountdownTimer();
      _subscribeToAllOrders();
    } catch (e) {
      print('❌ Error loading orders: $e');
      emit(OrdersError('Buyurtmalarni yuklashda xatolik: $e'));
    }
  }

  Future<void> refreshOrders() async {
    try {
      final orders = await _apiService.getAllOrders();
      if (!isClosed) {
        emit(OrdersLoaded(orders: orders));
      }
    } catch (e) {
      print('❌ Error refreshing orders: $e');
    }
  }

  void _subscribeToAllOrders() {
    try {
      _ordersSubscription?.unsubscribe();
      _ordersSubscription = _apiService.subscribeToAllOrders((payload) {
        print('📡 Orders updated: ${payload.eventType}');
        if (!isClosed) {
          refreshOrders();
        }
      });
    } catch (e) {
      print('❌ Failed to subscribe: $e');
    }
  }

  void _startCountdownTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (isClosed) {
        _countdownTimer?.cancel();
        return;
      }

      final currentState = state;
      if (currentState is OrdersLoaded) {
        final updatedOrders = currentState.orders.map((order) {
          final newSeconds = order.expiresAt.difference(DateTime.now()).inSeconds;
          final secondsRemaining = newSeconds > 0 ? newSeconds : 0;
          return order.copyWith(secondsRemaining: secondsRemaining);
        }).toList();

        if (!isClosed) {
          emit(OrdersLoaded(orders: updatedOrders));
        }
      }
    });
  }

  @override
  Future<void> close() {
    _countdownTimer?.cancel();
    _ordersSubscription?.unsubscribe();
    return super.close();
  }
}

// ============================================
// MINIMUM PRICE STATE
// ============================================
class MinimumPriceState extends Equatable {
  final double? minimumPrice;
  final bool isLoading;
  final String? errorMessage;

  const MinimumPriceState({
    this.minimumPrice,
    this.isLoading = false,
    this.errorMessage,
  });

  MinimumPriceState copyWith({
    double? minimumPrice,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool clearPrice = false,
  }) {
    return MinimumPriceState(
      minimumPrice: clearPrice ? null : (minimumPrice ?? this.minimumPrice),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [minimumPrice, isLoading, errorMessage];
}

// ============================================
// MINIMUM PRICE CUBIT
// ============================================
class MinimumPriceCubit extends Cubit<MinimumPriceState> {
  final OrdersApiService _apiService;
  RealtimeChannel? _numberSubscription;
  RealtimeChannel? _lockerSubscription;
  String? _currentNumber;
  Timer? _debounceTimer;

  MinimumPriceCubit(this._apiService) : super(const MinimumPriceState());

  Future<void> loadMinimumPrice(String number) async {
    // Debounce - tez-tez o'zgarishda ortiqcha so'rovlarni oldini olish
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _fetchMinimumPrice(number);
    });
  }

  Future<void> _fetchMinimumPrice(String number) async {
    if (number.isEmpty || number.length != 6) {
      if (!isClosed) {
        emit(const MinimumPriceState());
      }
      return;
    }

    try {
      if (!isClosed) {
        emit(state.copyWith(isLoading: true, clearError: true));
      }

      final price = await _apiService.getMinimumPrice(number);

      if (isClosed) return;

      if (price == null) {
        // Javon to'liq band (locker status: reserved/active/archived)
        emit(MinimumPriceState(
          minimumPrice: null,
          isLoading: false,
          errorMessage: '🔒 Ushbu javon allaqachon band qilingan!',
        ));
      } else {
        // Javon bo'sh yoki pending orderlar bor
        emit(MinimumPriceState(
          minimumPrice: price,
          isLoading: false,
          errorMessage: null,
        ));
        _subscribeToNumberAndLocker(number);
      }
    } catch (e) {
      print('❌ Error loading minimum price: $e');
      if (!isClosed) {
        emit(MinimumPriceState(
          minimumPrice: null,
          isLoading: false,
          errorMessage: 'Narx tekshirilmadi: $e',
        ));
      }
    }
  }

  void _subscribeToNumberAndLocker(String number) {
    if (_currentNumber == number &&
        _numberSubscription != null &&
        _lockerSubscription != null) {
      return;
    }

    try {
      // Eski subscriptionlarni bekor qilish
      _numberSubscription?.unsubscribe();
      _lockerSubscription?.unsubscribe();

      _currentNumber = number;

      // 1️⃣ ORDERS jadvaliga subscribe
      _numberSubscription = _apiService.subscribeToNumberOrders(number, (payload) {
        print('📡 Order changed for $number: ${payload.eventType}');
        if (!isClosed) {
          loadMinimumPrice(number);
        }
      });

      // 2️⃣ LOCKERS jadvaliga subscribe
      _lockerSubscription = _apiService.subscribeToLockerUpdates(number, (payload) {
        print('📡 Locker status changed for $number: ${payload.eventType}');
        if (!isClosed) {
          loadMinimumPrice(number);
        }
      });
    } catch (e) {
      print('❌ Failed to subscribe: $e');
    }
  }

  void reset() {
    _debounceTimer?.cancel();
    _numberSubscription?.unsubscribe();
    _lockerSubscription?.unsubscribe();
    _currentNumber = null;
    if (!isClosed) {
      emit(const MinimumPriceState());
    }
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    _numberSubscription?.unsubscribe();
    _lockerSubscription?.unsubscribe();
    return super.close();
  }
}

// ============================================
// CREATE ORDER STATE
// ============================================
abstract class CreateOrderState extends Equatable {
  const CreateOrderState();

  @override
  List<Object?> get props => [];
}

class CreateOrderInitial extends CreateOrderState {}

class CreateOrderLoading extends CreateOrderState {}

class CreateOrderSuccess extends CreateOrderState {
  final OrderModel order;

  const CreateOrderSuccess(this.order);

  @override
  List<Object?> get props => [order];
}

class CreateOrderError extends CreateOrderState {
  final String message;

  const CreateOrderError(this.message);

  @override
  List<Object?> get props => [message];
}

// ============================================
// CREATE ORDER CUBIT
// ============================================
class CreateOrderCubit extends Cubit<CreateOrderState> {
  final OrdersApiService _apiService;

  CreateOrderCubit(this._apiService) : super(CreateOrderInitial());

  Future<void> createOrder({
    required String number,
    required double amount,
    required String fullName,
    required String phone,
    required String telegram,
    required String region,
  }) async {
    try {
      if (isClosed) return;

      emit(CreateOrderLoading());

      // 1️⃣ RAQAM VALIDATSIYASI
      final numberError = _apiService.getNumberValidationError(number);
      if (numberError != null) {
        if (!isClosed) emit(CreateOrderError(numberError));
        return;
      }

      // 2️⃣ MATN MAYDONLARINI VALIDATSIYA QILISH
      if (fullName.trim().isEmpty) {
        if (!isClosed) emit(const CreateOrderError('Ism familiya kiritilishi shart'));
        return;
      }

      if (phone.trim().isEmpty) {
        if (!isClosed) emit(const CreateOrderError('Telefon raqami kiritilishi shart'));
        return;
      }

      if (telegram.trim().isEmpty) {
        if (!isClosed) emit(const CreateOrderError('Telegram username kiritilishi shart'));
        return;
      }

      if (region.trim().isEmpty) {
        if (!isClosed) emit(const CreateOrderError('Viloyat tanlanishi shart'));
        return;
      }

      // 3️⃣ SUMMA VALIDATSIYASI
      if (amount <= 0) {
        if (!isClosed) emit(const CreateOrderError('Summa 0 dan katta bo\'lishi kerak'));
        return;
      }

      // 4️⃣ API ORQALI ORDER YARATISH
      final order = await _apiService.createOrder(
        number: number.toUpperCase(),
        amount: amount,
        fullName: fullName.trim(),
        phone: phone.trim(),
        telegram: telegram.trim(),
        region: region.trim(),
      );

      if (!isClosed) {
        emit(CreateOrderSuccess(order));
      }
    } catch (e) {
      print('❌ Error creating order: $e');
      final errorMsg = e.toString().replaceAll('Exception: ', '');
      if (!isClosed) {
        emit(CreateOrderError(errorMsg));
      }
    }
  }

  void reset() {
    if (!isClosed) {
      emit(CreateOrderInitial());
    }
  }
}