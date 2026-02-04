class Race {
  final String id;
  final String name;
  final DateTime date;
  final String departureLocation;
  final double distance;
  final String weatherConditions;
  final List<RaceResult> results;
  final DateTime createdAt;
  final DateTime updatedAt;

  Race({
    required this.id,
    required this.name,
    required this.date,
    required this.departureLocation,
    required this.distance,
    required this.weatherConditions,
    this.results = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'date': date.toIso8601String(),
      'departureLocation': departureLocation,
      'distance': distance,
      'weatherConditions': weatherConditions,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Race.fromMap(Map<String, dynamic> map) {
    return Race(
      id: map['id'],
      name: map['name'],
      date: DateTime.parse(map['date']),
      departureLocation: map['departureLocation'],
      distance: map['distance'].toDouble(),
      weatherConditions: map['weatherConditions'],
      results: [],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  Race copyWith({
    String? id,
    String? name,
    DateTime? date,
    String? departureLocation,
    double? distance,
    String? weatherConditions,
    List<RaceResult>? results,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Race(
      id: id ?? this.id,
      name: name ?? this.name,
      date: date ?? this.date,
      departureLocation: departureLocation ?? this.departureLocation,
      distance: distance ?? this.distance,
      weatherConditions: weatherConditions ?? this.weatherConditions,
      results: results ?? this.results,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class RaceResult {
  final String id;
  final String raceId;
  final String pigeonId;
  final int position;
  final DateTime arrivalTime;
  final Duration flightTime;
  final double speed;
  final String? notes;

  RaceResult({
    required this.id,
    required this.raceId,
    required this.pigeonId,
    required this.position,
    required this.arrivalTime,
    required this.flightTime,
    required this.speed,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'raceId': raceId,
      'pigeonId': pigeonId,
      'position': position,
      'arrivalTime': arrivalTime.toIso8601String(),
      'flightTime': flightTime.inSeconds,
      'speed': speed,
      'notes': notes,
    };
  }

  factory RaceResult.fromMap(Map<String, dynamic> map) {
    return RaceResult(
      id: map['id'],
      raceId: map['raceId'],
      pigeonId: map['pigeonId'],
      position: map['position'],
      arrivalTime: DateTime.parse(map['arrivalTime']),
      flightTime: Duration(seconds: map['flightTime']),
      speed: map['speed'].toDouble(),
      notes: map['notes'],
    );
  }
}
