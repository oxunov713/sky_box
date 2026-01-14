import 'package:equatable/equatable.dart';

/// Order status enum
enum OrderStatus {
  pending,
  confirmed,
  expired,
  rejected;

  static OrderStatus fromString(String status) {
    return OrderStatus.values.firstWhere(
          (e) => e.name == status.toLowerCase(),
      orElse: () => OrderStatus.pending,
    );
  }
}

/// Order model representing a bid on a number
class OrderModel extends Equatable {
  final String id;
  final String userId;
  final String number;
  final double amount;
  final String fullName;
  final String phone;
  final String telegram;   // yangi maydon
  final String region;     // yangi maydon
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime expiresAt;
  final int secondsRemaining;
  final bool isHighestBid;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.number,
    required this.amount,
    required this.fullName,
    required this.phone,
    required this.telegram,  // qo'shildi
    required this.region,    // qo'shildi
    required this.status,
    required this.createdAt,
    required this.expiresAt,
    required this.secondsRemaining,
    required this.isHighestBid,
  });

  /// Check if order is still active (not expired)
  bool get isActive => status == OrderStatus.pending && secondsRemaining > 0;

  /// Get formatted time remaining (e.g., "2d 3h 45m")
  String get formattedTimeRemaining {
    if (secondsRemaining <= 0) return 'Muddati tugagan';

    final duration = Duration(seconds: secondsRemaining);
    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    final minutes = duration.inMinutes.remainder(60);

    if (days > 0) {
      return '${days}k ${hours}s ${minutes}d';
    } else if (hours > 0) {
      return '${hours}s ${minutes}d';
    } else {
      return '${minutes}d';
    }
  }

  /// Factory constructor from JSON
  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      userId: json['user_id'] as String? ?? '',
      number: json['number'] as String,
      amount: (json['amount'] as num).toDouble(),
      fullName: json['full_name'] as String,
      phone: json['phone'] as String,
      telegram: json['telegram'] as String? ?? '', // qo'shildi
      region: json['region'] as String? ?? '',     // qo'shildi
      status: OrderStatus.fromString(json['status'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      expiresAt: DateTime.parse(json['expires_at'] as String),
      secondsRemaining: (json['seconds_remaining'] as num?)?.toInt() ?? 0,
      isHighestBid: json['is_highest_bid'] as bool? ?? false,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'number': number,
      'amount': amount,
      'full_name': fullName,
      'phone': phone,
      'telegram': telegram, // qo'shildi
      'region': region,     // qo'shildi
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
      'expires_at': expiresAt.toIso8601String(),
      'seconds_remaining': secondsRemaining,
      'is_highest_bid': isHighestBid,
    };
  }

  /// Create a copy with updated fields
  OrderModel copyWith({
    String? id,
    String? userId,
    String? number,
    double? amount,
    String? fullName,
    String? phone,
    String? telegram,  // qo'shildi
    String? region,    // qo'shildi
    OrderStatus? status,
    DateTime? createdAt,
    DateTime? expiresAt,
    int? secondsRemaining,
    bool? isHighestBid,
  }) {
    return OrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      number: number ?? this.number,
      amount: amount ?? this.amount,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      telegram: telegram ?? this.telegram, // qo'shildi
      region: region ?? this.region,       // qo'shildi
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      secondsRemaining: secondsRemaining ?? this.secondsRemaining,
      isHighestBid: isHighestBid ?? this.isHighestBid,
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    number,
    amount,
    fullName,
    phone,
    telegram,   // qo'shildi
    region,     // qo'shildi
    status,
    createdAt,
    expiresAt,
    secondsRemaining,
    isHighestBid,
  ];
}


/// Response model for minimum price query
class MinimumPriceResponse {
  final double minimumPrice;
  final double? lastBidAmount;
  final bool hasExistingBids;

  const MinimumPriceResponse({
    required this.minimumPrice,
    this.lastBidAmount,
    required this.hasExistingBids,
  });

  factory MinimumPriceResponse.fromJson(Map<String, dynamic> json) {
    return MinimumPriceResponse(
      minimumPrice: (json['minimum_price'] as num).toDouble(),
      lastBidAmount: (json['last_bid_amount'] as num?)?.toDouble(),
      hasExistingBids: json['has_existing_bids'] as bool? ?? false,
    );
  }
}