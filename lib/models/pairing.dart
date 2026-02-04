class Pairing {
  final String id;
  final String maleId;
  final String femaleId;
  final DateTime pairedAt;
  final DateTime? unpairedAt;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Pairing({
    required this.id,
    required this.maleId,
    required this.femaleId,
    required this.pairedAt,
    this.unpairedAt,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isActive => unpairedAt == null;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'maleId': maleId,
      'femaleId': femaleId,
      'pairedAt': pairedAt.toIso8601String(),
      'unpairedAt': unpairedAt?.toIso8601String(),
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Pairing.fromMap(Map<String, dynamic> map) {
    return Pairing(
      id: map['id'],
      maleId: map['maleId'],
      femaleId: map['femaleId'],
      pairedAt: DateTime.parse(map['pairedAt']),
      unpairedAt: map['unpairedAt'] != null ? DateTime.parse(map['unpairedAt']) : null,
      notes: map['notes'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  Pairing copyWith({
    String? id,
    String? maleId,
    String? femaleId,
    DateTime? pairedAt,
    DateTime? unpairedAt,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Pairing(
      id: id ?? this.id,
      maleId: maleId ?? this.maleId,
      femaleId: femaleId ?? this.femaleId,
      pairedAt: pairedAt ?? this.pairedAt,
      unpairedAt: unpairedAt ?? this.unpairedAt,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
