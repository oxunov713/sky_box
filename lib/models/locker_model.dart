enum LockerStatus { available, reserved, active, archived  }

class LockerModel {
  final String id;
  final String number; // A111AA format
  final int capacityGb; // maksimal hajm (masalan 5)
  final double usedGb; // band qilingan hajm
  final double price; // narx (UZS)
  final LockerStatus status; // band yoki bo'shligi
  final String? ownerId;
  final String? ownerName;
  final DateTime? rentedAt;
  final DateTime? expiresAt;
  final bool isPremium; // premium raqammi
  final String? auctionId; // agar auksion orqali sotilgan bo'lsa
  final String passwordHash; // parol hash
  final int failedAttempts; // noto'g'ri urinishlar soni
  final DateTime? lockUntil; // vaqtinchalik bloklangan muddat
  final String region; // masalan "UZ"
  final DateTime createdAt;
  final DateTime updatedAt;

  LockerModel({
    required this.id,
    required this.number,
    required this.capacityGb,
    required this.usedGb,
    required this.price,
    required this.status,
    this.ownerId,
    this.ownerName,
    this.rentedAt,
    this.expiresAt,
    this.isPremium = false,
    this.auctionId,
    required this.passwordHash,
    this.failedAttempts = 0,
    this.lockUntil,
    this.region = "UZ",
    required this.createdAt,
    required this.updatedAt,
  });

  factory LockerModel.fromJson(Map<String, dynamic> json) {
    return LockerModel(
      id: json['id'] as String,
      number: json['number'] as String,
      capacityGb: json['capacity_gb'] as int? ?? 0,
      usedGb: (json['used_gb'] as num?)?.toDouble() ?? 0.0,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      status: LockerStatus.values.firstWhere(
            (e) => e.name == json['status'],
        orElse: () => LockerStatus.available,
      ),
      ownerId: json['owner_id'] as String?,            // nullable
      ownerName: json['owner_name'] as String?,        // nullable
      rentedAt: json['rented_at'] != null
          ? DateTime.parse(json['rented_at'])
          : null,
      expiresAt: json['expires_at'] != null
          ? DateTime.parse(json['expires_at'])
          : null,
      isPremium: json['is_premium'] as bool? ?? false,
      auctionId: json['auction_id'] as String?,        // nullable
      passwordHash: json['password_hash'] as String? ?? '', // provide default empty string
      failedAttempts: json['failed_attempts'] as int? ?? 0,
      lockUntil: json['lock_until'] != null
          ? DateTime.parse(json['lock_until'])
          : null,
      region: json['region'] as String? ?? "UZ",       // default value
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }



  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'number': number,
      'capacityGb': capacityGb,
      'usedGb': usedGb,
      'price': price,
      'status': status.name,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'rentedAt': rentedAt?.toIso8601String(),
      'expiresAt': expiresAt?.toIso8601String(),
      'isPremium': isPremium,
      'auctionId': auctionId,
      'passwordHash': passwordHash,
      'failedAttempts': failedAttempts,
      'lockUntil': lockUntil?.toIso8601String(),
      'region': region,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  LockerModel copyWith({
    String? id,
    String? number,
    int? capacityGb,
    double? usedGb,
    double? price,
    LockerStatus? status,
    String? ownerId,
    String? ownerName,
    DateTime? rentedAt,
    DateTime? expiresAt,
    bool? isPremium,
    String? auctionId,
    String? passwordHash,
    int? failedAttempts,
    DateTime? lockUntil,
    String? region,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LockerModel(
      id: id ?? this.id,
      number: number ?? this.number,
      capacityGb: capacityGb ?? this.capacityGb,
      usedGb: usedGb ?? this.usedGb,
      price: price ?? this.price,
      status: status ?? this.status,
      ownerId: ownerId ?? this.ownerId,
      ownerName: ownerName ?? this.ownerName,
      rentedAt: rentedAt ?? this.rentedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      isPremium: isPremium ?? this.isPremium,
      auctionId: auctionId ?? this.auctionId,
      passwordHash: passwordHash ?? this.passwordHash,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      lockUntil: lockUntil ?? this.lockUntil,
      region: region ?? this.region,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
