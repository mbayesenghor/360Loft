class Pigeon {
  final String id;
  final String ringNumber;
  final int ringYear;
  final String? name;
  final String gender;
  final DateTime? birthDate;
  final String color;
  final String breed;
  final String? motherId;
  final String? fatherId;
  final List<String> childrenIds;
  final bool isActive;
  final String lifeStatus;
  final String? notes;
  final String? imagePath;
  final DateTime createdAt;
  final DateTime updatedAt;

  Pigeon({
    required this.id,
    required this.ringNumber,
    required this.ringYear,
    this.name,
    required this.gender,
    this.birthDate,
    required this.color,
    required this.breed,
    this.motherId,
    this.fatherId,
    this.childrenIds = const [],
    this.isActive = true,
    this.lifeStatus = 'Vivant',
    this.notes,
    this.imagePath,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ringNumber': ringNumber,
      'ringYear': ringYear,
      'name': name,
      'gender': gender,
      'birthDate': birthDate?.toIso8601String(),
      'color': color,
      'breed': breed,
      'motherId': motherId,
      'fatherId': fatherId,
      'childrenIds': childrenIds.join(','),
      'isActive': isActive ? 1 : 0,
      'lifeStatus': lifeStatus,
      'notes': notes,
      'imagePath': imagePath,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Pigeon.fromMap(Map<String, dynamic> map) {
    final isActive = map['isActive'] == 1;
    final lifeStatusRaw = map['lifeStatus'] as String?;

    return Pigeon(
      id: map['id'],
      ringNumber: map['ringNumber'],
      ringYear: map['ringYear'] is int
          ? map['ringYear'] as int
          : int.tryParse('${map['ringYear'] ?? ''}') ?? DateTime.now().year,
      name: (map['name'] as String?)?.trim().isEmpty == true ? null : map['name'],
      gender: map['gender'],
      birthDate: map['birthDate'] == null || (map['birthDate'] as String).isEmpty
          ? null
          : DateTime.parse(map['birthDate']),
      color: map['color'],
      breed: map['breed'],
      motherId: map['motherId'],
      fatherId: map['fatherId'],
      childrenIds: map['childrenIds'] != null 
          ? (map['childrenIds'] as String).split(',').where((id) => id.isNotEmpty).toList()
          : [],
      isActive: isActive,
      lifeStatus: lifeStatusRaw ?? (isActive ? 'Vivant' : 'Perdu'),
      notes: map['notes'],
      imagePath: map['imagePath'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  Pigeon copyWith({
    String? id,
    String? ringNumber,
    int? ringYear,
    String? name,
    String? gender,
    DateTime? birthDate,
    String? color,
    String? breed,
    String? motherId,
    String? fatherId,
    List<String>? childrenIds,
    bool? isActive,
    String? lifeStatus,
    String? notes,
    String? imagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Pigeon(
      id: id ?? this.id,
      ringNumber: ringNumber ?? this.ringNumber,
      ringYear: ringYear ?? this.ringYear,
      name: name ?? this.name,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      color: color ?? this.color,
      breed: breed ?? this.breed,
      motherId: motherId ?? this.motherId,
      fatherId: fatherId ?? this.fatherId,
      childrenIds: childrenIds ?? this.childrenIds,
      isActive: isActive ?? this.isActive,
      lifeStatus: lifeStatus ?? this.lifeStatus,
      notes: notes ?? this.notes,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  int? get age {
    final birthDate = this.birthDate;
    if (birthDate == null) return null;

    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month || 
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }
}
