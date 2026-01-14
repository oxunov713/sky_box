import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/order_model.dart';

class OrdersApiService {
  final SupabaseClient _client = Supabase.instance.client;

  // Number format regex: A000AA
  static final RegExp numberRegex = RegExp(r'^[A-Z]{1}[0-9]{3}[A-Z]{2}$');

  // ============================================
  // LOGGER METHODS
  // ============================================

  void _logInfo(String method, String message) {
    print('✅ [$method] $message');
  }

  void _logError(String method, String message, {dynamic error}) {
    print('❌ [$method] $message ${error != null ? 'Error: $error' : ''}');
  }

  void _logSuccess(String method, String message) {
    print('🎉 [$method] $message');
  }

  // ============================================
  // VALIDATION
  // ============================================

  /// Validate number format (A000AA)
  bool validateNumberFormat(String number) {
    return numberRegex.hasMatch(number.toUpperCase());
  }

  /// Get validation error message for number
  String? getNumberValidationError(String number) {
    if (number.isEmpty) {
      return 'Raqam kiritilishi shart';
    }
    if (number.length != 6) {
      return 'Raqam 6 ta belgidan iborat bo\'lishi kerak';
    }
    if (!validateNumberFormat(number)) {
      return 'Noto\'g\'ri format. Namuna: A123BC';
    }
    return null;
  }

  // ============================================
  // MINIMUM PRICE WITH LOCKER CHECK
  // ============================================

  /// Get minimum price for a number
  /// Returns:
  /// - null if locker is RESERVED/ACTIVE/ARCHIVED (completely unavailable)
  /// - highest bid amount if there are pending orders (user can outbid)
  /// - configured minimum price if locker is AVAILABLE with no orders
  // ============================================
  // MINIMUM PRICE FOR HRRRHH FORMAT (15K-200K)
  // ============================================

  /// Get minimum price for a number (Harf+Raqam+Raqam+Raqam+Harf+Harf)
  // ============================================
  // MINIMUM PRICE FOR HRRRHH FORMAT
  // ============================================

  /// Get minimum price for a number (Harf+Raqam+Raqam+Raqam+Harf+Harf)
  Future<double> getMinimumPrice(String number) async {
    const method = 'getMinimumPrice';
    try {
      _logInfo(method, 'Fetching minimum price for number: $number');

      // Validate HRRRHH format
      if (!validateNumberFormat(number)) {
        throw Exception(
          'Notoʻgʻri format. Harf+Raqam+Raqam+Raqam+Harf+Harf boʻlishi kerak',
        );
      }

      // 1️⃣ LOCKER STATUSINI TEKSHIRISH
      final lockerResponse = await _client
          .from('lockers')
          .select('status')
          .eq('number', number.toUpperCase())
          .maybeSingle();

      if (lockerResponse != null) {
        final lockerStatus = lockerResponse['status'] as String;
        if (lockerStatus == 'reserved' ||
            lockerStatus == 'active' ||
            lockerStatus == 'archived') {
          throw Exception('❌ Ushbu javon allaqachon band qilingan!');
        }
      }

      // 2️⃣ PENDING ORDERLARNI TEKSHIRISH
      final pendingOrders = await _client
          .from('orders')
          .select('amount')
          .eq('number', number.toUpperCase())
          .eq('status', 'pending')
          .order('amount', ascending: false);

      if (pendingOrders.isNotEmpty) {
        final highestBid = (pendingOrders.first['amount'] as num).toDouble();
        final nextBid = (highestBid * 1.05).ceilToDouble();
        _logInfo(method, 'Existing bid: $highestBid -> Next: $nextBid');
        return nextBid;
      }

      // 3️⃣ PATTERN MATCHING
      final patterns = _generatePatternsForHRRRHH(number);
      _logInfo(method, 'Generated patterns: $patterns');

      final configResponse = await _client
          .from('numbers_config')
          .select('number_pattern, min_price, priority')
          .inFilter('number_pattern', patterns)
          .order('priority', ascending: false)
          .order('min_price', ascending: false)
          .limit(1);

      if (configResponse.isNotEmpty) {
        final config = configResponse.first;
        final minPrice = (config['min_price'] as num).toDouble();
        final pattern = config['number_pattern'] as String;
        _logSuccess(method, 'Pattern matched: $pattern -> $minPrice');
        return minPrice;
      }



      // 4️⃣ DEFAULT NARX
      _logInfo(method, 'No pattern match, using default: 500000');
      return 500000.0;
    } catch (e) {
      _logError(method, 'Failed to get minimum price', error: e);
      rethrow;
    }
  }

  /// Generate patterns for HRRRHH format
  List<String> _generatePatternsForHRRRHH(String number) {
    final patterns = <String>[];
    final upperNumber = number.toUpperCase();

    // Formatni tekshirish: H R R R H H
    if (upperNumber.length != 6) return ['******'];

    final firstChar = upperNumber[0]; // H
    final digits = upperNumber.substring(1, 4); // RRR
    final lastTwoChars = upperNumber.substring(4); // HH

    // 1. TO'LIQ PATTERNLAR
    patterns.add('$firstChar***$lastTwoChars'); // A***BC

    // 2. HARFLAR PATTERNLARI
    // Birinchi va oxirgi harflar
    patterns.add('$firstChar*****'); // A*****
    patterns.add('*****$lastTwoChars'); // ****BC

    // Bir xil harflar
    if (firstChar == upperNumber[4]) {
      patterns.add('$firstChar****$firstChar'); // A****A
    }
    if (upperNumber[4] == upperNumber[5]) {
      patterns.add('****${upperNumber[4]}${upperNumber[5]}'); // ****AA
    }

    // 3. RAQAMLAR PATTERNLARI
    // 3 ta bir xil raqam
    if (digits[0] == digits[1] && digits[1] == digits[2]) {
      patterns.add('**${digits[0]}${digits[0]}${digits[0]}*'); // **000*
    }

    // 2 ta bir xil raqam
    if (digits[0] == digits[1])
      patterns.add('**${digits[0]}${digits[0]}**'); // **00**
    if (digits[1] == digits[2])
      patterns.add('***${digits[1]}${digits[1]}*'); // ***00*

    // Ketma-ket raqamlar
    if (_isSequential(digits)) {
      patterns.add('**###*'); // **123*
    }

    // Ters ketma-ket
    if (_isReverseSequential(digits)) {
      patterns.add('**###*'); // **321*
    }

    // Maxsus raqamlar
    if (digits == '000') patterns.add('**000*');
    if (digits == '111') patterns.add('**111*');
    if (digits == '777') patterns.add('**777*');
    if (digits == '999') patterns.add('**999*');
    if (digits == '123') patterns.add('**123*');
    if (digits == '321') patterns.add('**321*');

    // 7 raqami bor
    if (digits.contains('7')) {
      patterns.add('**7**');
    }

    // 4. UMUMIY PATTERNLAR
    patterns.add('******'); // Barcha raqamlar

    return patterns.toSet().toList();
  }

  /// Check if digits are sequential (123, 234, 345, etc)
  bool _isSequential(String digits) {
    try {
      final nums = digits.split('').map(int.parse).toList();
      return nums[0] + 1 == nums[1] && nums[1] + 1 == nums[2];
    } catch (e) {
      return false;
    }
  }

  /// Check if digits are reverse sequential (321, 432, 543, etc)
  bool _isReverseSequential(String digits) {
    try {
      final nums = digits.split('').map(int.parse).toList();
      return nums[0] - 1 == nums[1] && nums[1] - 1 == nums[2];
    } catch (e) {
      return false;
    }
  }

  /// Extract pattern from number (A***AA)
  String _extractPattern(String number) {
    if (number.length != 6) return number;
    return '${number[0]}***${number.substring(4)}';
  }

  // ============================================
  // CREATE ORDER (Authsiz)
  // ============================================

  /// Create a new order (place a bid)
  /// Returns the created order if successful
  /// Create a new order with price validation
  Future<OrderModel> createOrder({
    required String number,
    required double amount,
    required String fullName,
    required String phone,
    required String telegram,
    required String region,
  }) async {
    const method = 'createOrder';
    try {
      _logInfo(method, 'Creating order: $number for $amount');

      // Validate number format
      if (!validateNumberFormat(number)) {
        throw Exception(
          'Notoʻgʻri raqam formati. Harf+3Raqam+2Harf boʻlishi kerak.',
        );
      }

      // 1️⃣ Locker statusini tekshirish
      final lockerResponse = await _client
          .from('lockers')
          .select('status')
          .eq('number', number.toUpperCase())
          .maybeSingle();

      if (lockerResponse != null) {
        final lockerStatus = lockerResponse['status'] as String;
        if (lockerStatus == 'reserved' ||
            lockerStatus == 'active' ||
            lockerStatus == 'archived') {
          throw Exception('❌ Ushbu javon allaqachon band qilingan!');
        }
      }

      // 2️⃣ Minimum narxni olish
      final minPrice = await getMinimumPrice(number);

      // 3️⃣ Taklif summasi minimum narxdan yuqori bo'lishi kerak
      if (amount < minPrice) {
        throw Exception('Minimal taklif: ${_formatPrice(minPrice)}');
      }

      // 4️⃣ MAKSIMAL NARXNI TEKSHIRISH (200,000)
      if (amount > 200000) {
        throw Exception('Maksimal taklif: 200,000 soʻm');
      }

      // 5️⃣ Order yaratish
      final response = await _client
          .from('orders')
          .insert({
            'number': number.toUpperCase(),
            'amount': amount,
            'full_name': fullName,
            'phone': phone,
            'telegram': telegram,
            'region': region,
            'status': 'pending',
            'expires_at': DateTime.now()
                .add(Duration(hours: 24))
                .toIso8601String(),
            'created_at': DateTime.now().toIso8601String(),
          })
          .select()
          .single();

      _logSuccess(method, 'Order created: ${response['id']}');
      return await getOrderById(response['id']);
    } catch (e) {
      _logError(method, 'Failed to create order', error: e);
      rethrow;
    }
  }

  /// Format price for display
  String _formatPrice(double price) {
    if (price >= 1000) {
      return '${(price / 1000).toStringAsFixed(0)} ming soʻm';
    }
    return '${price.toInt()} soʻm';
  }

  // ============================================
  // FETCH ORDERS (Authsiz - Barcha orderlar)
  // ============================================

  /// Get all orders (auth bo'lmasa, barcha orderlar)
  Future<List<OrderModel>> getAllOrders({
    String? status,
    int limit = 50,
    int page = 1,
  }) async {
    const method = 'getAllOrders';
    try {
      _logInfo(method, 'Fetching all orders - Status: $status, Page: $page');

      var query = _client.from('orders').select();

      if (status != null && status.isNotEmpty) {
        query = query.eq('status', status);
      }

      final response = await query
          .order('created_at', ascending: false)
          .range((page - 1) * limit, page * limit - 1);

      final orders = (response as List).map((json) {
        final expiresAt = DateTime.parse(json['expires_at']);
        final secondsRemaining = expiresAt.difference(DateTime.now()).inSeconds;

        return OrderModel.fromJson({
          ...json,
          'seconds_remaining': secondsRemaining > 0 ? secondsRemaining : 0,
          'is_highest_bid': _isHighestBid(json, response),
        });
      }).toList();

      _logSuccess(method, 'Fetched ${orders.length} orders');
      return orders;
    } catch (e) {
      _logError(method, 'Failed to fetch all orders', error: e);
      return []; // Bo'sh list qaytarish crash o'rniga
    }
  }

  /// Check if order is the highest bid for its number
  bool _isHighestBid(Map<String, dynamic> order, List<dynamic> allOrders) {
    try {
      final number = order['number'];
      final numberOrders = allOrders
          .where((o) => o['number'] == number && o['status'] == 'pending')
          .toList();

      if (numberOrders.isEmpty) return false;

      final highestAmount = numberOrders
          .map((o) => (o['amount'] as num).toDouble())
          .reduce((a, b) => a > b ? a : b);

      return (order['amount'] as num).toDouble() == highestAmount;
    } catch (e) {
      _logError('_isHighestBid', 'Error checking highest bid', error: e);
      return false;
    }
  }

  /// Get a specific order by ID
  Future<OrderModel> getOrderById(String orderId) async {
    const method = 'getOrderById';
    try {
      _logInfo(method, 'Fetching order: $orderId');

      final response = await _client
          .from('orders')
          .select()
          .eq('id', orderId)
          .single();

      // Calculate seconds remaining
      final expiresAt = DateTime.parse(response['expires_at']);
      final secondsRemaining = expiresAt.difference(DateTime.now()).inSeconds;

      // Check if this is highest bid
      final highestBid = await getHighestBidForNumber(response['number']);
      final isHighestBid = highestBid?.id == orderId;

      final orderData = {
        ...response,
        'seconds_remaining': secondsRemaining > 0 ? secondsRemaining : 0,
        'is_highest_bid': isHighestBid,
      };

      _logSuccess(method, 'Order fetched successfully');
      return OrderModel.fromJson(orderData);
    } catch (e) {
      _logError(method, 'Failed to fetch order', error: e);
      rethrow;
    }
  }

  /// Get all orders for a specific number
  Future<List<OrderModel>> getOrdersByNumber(String number) async {
    const method = 'getOrdersByNumber';
    try {
      _logInfo(method, 'Fetching orders for number: $number');

      final response = await _client
          .from('orders')
          .select()
          .eq('number', number.toUpperCase())
          .order('created_at', ascending: false);

      final orders = (response as List).map((json) {
        final expiresAt = DateTime.parse(json['expires_at']);
        final secondsRemaining = expiresAt.difference(DateTime.now()).inSeconds;

        return OrderModel.fromJson({
          ...json,
          'seconds_remaining': secondsRemaining > 0 ? secondsRemaining : 0,
          'is_highest_bid': false,
        });
      }).toList();

      // Mark highest bid
      if (orders.isNotEmpty) {
        final pendingOrders = orders
            .where((o) => o.status == 'pending')
            .toList();
        if (pendingOrders.isNotEmpty) {
          final highestAmount = pendingOrders
              .map((o) => o.amount)
              .reduce((a, b) => a > b ? a : b);

          for (var i = 0; i < orders.length; i++) {
            if (orders[i].status == 'pending' &&
                orders[i].amount == highestAmount) {
              orders[i] = orders[i].copyWith(isHighestBid: true);
            }
          }
        }
      }

      _logSuccess(method, 'Fetched ${orders.length} orders for $number');
      return orders;
    } catch (e) {
      _logError(method, 'Failed to fetch orders by number', error: e);
      return []; // Bo'sh list qaytarish
    }
  }

  /// Get recent orders (last 24 hours)
  Future<List<OrderModel>> getRecentOrders({int limit = 20}) async {
    const method = 'getRecentOrders';
    try {
      _logInfo(method, 'Fetching recent orders');

      final yesterday = DateTime.now().subtract(Duration(days: 1));

      final response = await _client
          .from('orders')
          .select()
          .gte('created_at', yesterday.toIso8601String())
          .order('created_at', ascending: false)
          .limit(limit);

      final orders = (response as List).map((json) {
        final expiresAt = DateTime.parse(json['expires_at']);
        final secondsRemaining = expiresAt.difference(DateTime.now()).inSeconds;

        return OrderModel.fromJson({
          ...json,
          'seconds_remaining': secondsRemaining > 0 ? secondsRemaining : 0,
          'is_highest_bid': false,
        });
      }).toList();

      _logSuccess(method, 'Fetched ${orders.length} recent orders');
      return orders;
    } catch (e) {
      _logError(method, 'Failed to fetch recent orders', error: e);
      return [];
    }
  }

  // ============================================
  // REALTIME SUBSCRIPTIONS (Authsiz)
  // ============================================

  /// Subscribe to all orders updates
  RealtimeChannel subscribeToAllOrders(
    void Function(PostgresChangePayload) callback,
  ) {
    const method = 'subscribeToAllOrders';
    try {
      _logInfo(method, 'Subscribing to all orders');

      final channel = _client
          .channel('all_orders')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'orders',
            callback: callback,
          )
          .subscribe();

      _logSuccess(method, 'Subscribed to all orders');
      return channel;
    } catch (e) {
      _logError(method, 'Failed to subscribe to all orders', error: e);
      rethrow;
    }
  }

  /// Subscribe to orders for a specific number
  RealtimeChannel subscribeToNumberOrders(
    String number,
    void Function(PostgresChangePayload) callback,
  ) {
    const method = 'subscribeToNumberOrders';
    try {
      _logInfo(method, 'Subscribing to orders for number: $number');

      final channel = _client
          .channel('number_orders:$number')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'orders',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'number',
              value: number.toUpperCase(),
            ),
            callback: callback,
          )
          .subscribe();

      _logSuccess(method, 'Subscribed to number orders: $number');
      return channel;
    } catch (e) {
      _logError(method, 'Failed to subscribe to number orders', error: e);
      rethrow;
    }
  }

  /// Subscribe to locker updates for a specific number
  RealtimeChannel subscribeToLockerUpdates(
    String number,
    void Function(PostgresChangePayload) callback,
  ) {
    const method = 'subscribeToLockerUpdates';
    try {
      _logInfo(method, 'Subscribing to locker updates for: $number');

      final channel = _client
          .channel('locker_updates:$number')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'lockers',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'number',
              value: number.toUpperCase(),
            ),
            callback: callback,
          )
          .subscribe();

      _logSuccess(method, 'Subscribed to locker updates: $number');
      return channel;
    } catch (e) {
      _logError(method, 'Failed to subscribe to locker updates', error: e);
      rethrow;
    }
  }

  /// Unsubscribe from a channel
  Future<void> unsubscribeFromChannel(RealtimeChannel channel) async {
    const method = 'unsubscribeFromChannel';
    try {
      _logInfo(method, 'Unsubscribing from channel: ${channel.topic}');
      await _client.removeChannel(channel);
      _logSuccess(method, 'Unsubscribed successfully');
    } catch (e) {
      _logError(method, 'Failed to unsubscribe', error: e);
    }
  }

  // ============================================
  // UTILITY METHODS
  // ============================================

  /// Check if a number is available (has no pending orders and locker is available)
  Future<bool> isNumberAvailable(String number) async {
    const method = 'isNumberAvailable';
    try {
      _logInfo(method, 'Checking availability for: $number');

      // Check locker status first
      final lockerResponse = await _client
          .from('lockers')
          .select('status')
          .eq('number', number.toUpperCase())
          .maybeSingle();

      if (lockerResponse != null) {
        final status = lockerResponse['status'] as String;
        if (status != 'available') {
          _logInfo(method, 'Locker is $status - not available');
          return false;
        }
      }

      // Check pending orders
      final response = await _client
          .from('orders')
          .select('id')
          .eq('number', number.toUpperCase())
          .eq('status', 'pending')
          .maybeSingle();

      final isAvailable = response == null;
      _logSuccess(method, 'Number available: $isAvailable');

      return isAvailable;
    } catch (e) {
      _logError(method, 'Failed to check availability', error: e);
      return false;
    }
  }

  /// Get the highest bid for a number
  Future<OrderModel?> getHighestBidForNumber(String number) async {
    const method = 'getHighestBidForNumber';
    try {
      _logInfo(method, 'Getting highest bid for: $number');

      final response = await _client
          .from('orders')
          .select()
          .eq('number', number.toUpperCase())
          .eq('status', 'pending')
          .order('amount', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response == null) {
        _logInfo(method, 'No bids found for: $number');
        return null;
      }

      final expiresAt = DateTime.parse(response['expires_at']);
      final secondsRemaining = expiresAt.difference(DateTime.now()).inSeconds;

      final order = OrderModel.fromJson({
        ...response,
        'seconds_remaining': secondsRemaining > 0 ? secondsRemaining : 0,
        'is_highest_bid': true,
      });

      _logSuccess(method, 'Highest bid: ${order.amount}');
      return order;
    } catch (e) {
      _logError(method, 'Failed to get highest bid', error: e);
      return null;
    }
  }

  /// Get orders statistics
  Future<Map<String, dynamic>> getOrdersStatistics() async {
    const method = 'getOrdersStatistics';
    try {
      _logInfo(method, 'Fetching orders statistics');

      final pendingResponse = await _client
          .from('orders')
          .select('id')
          .eq('status', 'pending');

      final completedResponse = await _client
          .from('orders')
          .select('id')
          .eq('status', 'completed');

      final expiredResponse = await _client
          .from('orders')
          .select('id')
          .eq('status', 'expired');

      final stats = {
        'total':
            pendingResponse.length +
            completedResponse.length +
            expiredResponse.length,
        'pending': pendingResponse.length,
        'completed': completedResponse.length,
        'expired': expiredResponse.length,
        'active_numbers': await _getUniquePendingNumbers(),
      };

      _logSuccess(method, 'Statistics: $stats');
      return stats;
    } catch (e) {
      _logError(method, 'Failed to get statistics', error: e);
      return {
        'total': 0,
        'pending': 0,
        'completed': 0,
        'expired': 0,
        'active_numbers': 0,
      };
    }
  }

  /// Get count of unique numbers with pending orders
  Future<int> _getUniquePendingNumbers() async {
    try {
      final response = await _client
          .from('orders')
          .select('number')
          .eq('status', 'pending');

      final uniqueNumbers = (response as List)
          .map((item) => item['number'])
          .toSet()
          .length;

      return uniqueNumbers;
    } catch (e) {
      return 0;
    }
  }
}
