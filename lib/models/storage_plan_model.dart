// lib/models/storage_plan_model.dart

import 'package:flutter/material.dart';

class StoragePlanModel {
  final String id;
  final String planCode;
  final String name;
  final int storageCapacityGb;
  final double priceMonthly;
  final bool isFree;
  final bool isPopular;
  final String colorHex;
  final List<String> features;
  final int sortOrder;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  StoragePlanModel({
    required this.id,
    required this.planCode,
    required this.name,
    required this.storageCapacityGb,
    required this.priceMonthly,
    this.isFree = false,
    this.isPopular = false,
    this.colorHex = '#5E72E4',
    this.features = const [],
    this.sortOrder = 0,
    this.isActive = true,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // ============================================
  // FROM JSON
  // ============================================

  factory StoragePlanModel.fromJson(Map<String, dynamic> json) {
    return StoragePlanModel(
      id: json['id'] as String,
      planCode: json['plan_code'] as String,
      name: json['name'] as String,
      storageCapacityGb: json['storage_gb'] as int,
      priceMonthly: (json['price_monthly'] as num).toDouble(),
      isFree: json['is_free'] as bool? ?? false,
      isPopular: json['is_popular'] as bool? ?? false,
      colorHex: json['color_hex'] as String? ?? '#5E72E4',
      features: json['features'] != null
          ? List<String>.from(json['features'] as List)
          : [],
      sortOrder: json['sort_order'] as int? ?? 0,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  // ============================================
  // TO JSON
  // ============================================

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plan_code': planCode,
      'name': name,
      'storage_gb': storageCapacityGb,
      'price_monthly': priceMonthly,
      'is_free': isFree,
      'is_popular': isPopular,
      'color_hex': colorHex,
      'features': features,
      'sort_order': sortOrder,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // ============================================
  // GETTERS
  // ============================================

  // Price display getter (compatibility with old code)
  double get price => priceMonthly;

  // Title display getter (compatibility with old code)
  String get title => name;

  // Icon based on storage size
  IconData get icon {
    if (storageCapacityGb <= 2) return Icons.cloud_outlined;
    if (storageCapacityGb <= 5) return Icons.cloud_queue;
    if (storageCapacityGb <= 20) return Icons.cloud;
    if (storageCapacityGb <= 50) return Icons.cloud_circle;
    return Icons.cloud_done;
  }

  // Color
  Color get color {
    try {
      return Color(int.parse(colorHex.replaceFirst('#', '0xFF')));
    } catch (e) {
      return const Color(0xFF5E72E4);
    }
  }

  // Display name with GB
  String get displayName => '$name ($storageCapacityGb GB)';

  // Price per GB
  double get pricePerGb {
    if (storageCapacityGb == 0 || isFree) return 0;
    return priceMonthly / storageCapacityGb;
  }

  // Is upgrade available
  bool isUpgradeFrom(StoragePlanModel currentPlan) {
    return storageCapacityGb > currentPlan.storageCapacityGb;
  }

  // Is downgrade
  bool isDowngradeFrom(StoragePlanModel currentPlan) {
    return storageCapacityGb < currentPlan.storageCapacityGb;
  }

  // ============================================
  // COPY WITH
  // ============================================

  StoragePlanModel copyWith({
    String? id,
    String? planCode,
    String? name,
    int? storageCapacityGb,
    double? priceMonthly,
    bool? isFree,
    bool? isPopular,
    String? colorHex,
    List<String>? features,
    int? sortOrder,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return StoragePlanModel(
      id: id ?? this.id,
      planCode: planCode ?? this.planCode,
      name: name ?? this.name,
      storageCapacityGb: storageCapacityGb ?? this.storageCapacityGb,
      priceMonthly: priceMonthly ?? this.priceMonthly,
      isFree: isFree ?? this.isFree,
      isPopular: isPopular ?? this.isPopular,
      colorHex: colorHex ?? this.colorHex,
      features: features ?? this.features,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'StoragePlanModel(name: $name, storage: ${storageCapacityGb}GB, price: $priceMonthly)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is StoragePlanModel &&
        other.id == id &&
        other.planCode == planCode;
  }

  @override
  int get hashCode => id.hashCode ^ planCode.hashCode;
}