class NestCycle {
  final String id;
  final String pairingId;
  final DateTime laidAt;
  final DateTime? expectedHatchAt;
  final DateTime? hatchedAt;
  final DateTime? ringedAt;
  final int eggsCount;
  final int hatchedCount;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  NestCycle({
    required this.id,
    required this.pairingId,
    required this.laidAt,
    this.expectedHatchAt,
    this.hatchedAt,
    this.ringedAt,
    this.eggsCount = 2,
    this.hatchedCount = 0,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  double? get hatchRate {
    if (eggsCount <= 0) return null;
    return hatchedCount / eggsCount;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'pairingId': pairingId,
      'laidAt': laidAt.toIso8601String(),
      'expectedHatchAt': expectedHatchAt?.toIso8601String(),
      'hatchedAt': hatchedAt?.toIso8601String(),
      'ringedAt': ringedAt?.toIso8601String(),
      'eggsCount': eggsCount,
      'hatchedCount': hatchedCount,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory NestCycle.fromMap(Map<String, dynamic> map) {
    return NestCycle(
      id: map['id'],
      pairingId: map['pairingId'],
      laidAt: DateTime.parse(map['laidAt']),
      expectedHatchAt: map['expectedHatchAt'] != null
          ? DateTime.parse(map['expectedHatchAt'])
          : null,
      hatchedAt: map['hatchedAt'] != null ? DateTime.parse(map['hatchedAt']) : null,
      ringedAt: map['ringedAt'] != null ? DateTime.parse(map['ringedAt']) : null,
      eggsCount: map['eggsCount'],
      hatchedCount: map['hatchedCount'],
      notes: map['notes'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  NestCycle copyWith({
    String? id,
    String? pairingId,
    DateTime? laidAt,
    DateTime? expectedHatchAt,
    DateTime? hatchedAt,
    DateTime? ringedAt,
    int? eggsCount,
    int? hatchedCount,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NestCycle(
      id: id ?? this.id,
      pairingId: pairingId ?? this.pairingId,
      laidAt: laidAt ?? this.laidAt,
      expectedHatchAt: expectedHatchAt ?? this.expectedHatchAt,
      hatchedAt: hatchedAt ?? this.hatchedAt,
      ringedAt: ringedAt ?? this.ringedAt,
      eggsCount: eggsCount ?? this.eggsCount,
      hatchedCount: hatchedCount ?? this.hatchedCount,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
