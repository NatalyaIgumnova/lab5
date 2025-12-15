import 'dart:convert';

class Calculation {
  final int? id;
  final double mass;
  final double velocity;
  final double kineticEnergy;
  final bool isAgreed;
  final DateTime timestamp;

  Calculation({
    this.id,
    this.mass = 0,
    this.velocity = 0,
    this.kineticEnergy = 0,
    this.isAgreed = false,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  // Фабричный метод для создания пустого объекта
  factory Calculation.empty() {
    return Calculation();
  }

  Calculation copyWith({
    int? id,
    double? mass,
    double? velocity,
    double? kineticEnergy,
    bool? isAgreed,
    DateTime? timestamp,
  }) {
    return Calculation(
      id: id ?? this.id,
      mass: mass ?? this.mass,
      velocity: velocity ?? this.velocity,
      kineticEnergy: kineticEnergy ?? this.kineticEnergy,
      isAgreed: isAgreed ?? this.isAgreed,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'mass': mass,
      'velocity': velocity,
      'kineticEnergy': kineticEnergy,
      'isAgreed': isAgreed ? 1 : 0,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory Calculation.fromMap(Map<String, dynamic> map) {
    return Calculation(
      id: map['id']?.toInt(),
      mass: map['mass']?.toDouble() ?? 0.0,
      velocity: map['velocity']?.toDouble() ?? 0.0,
      kineticEnergy: map['kineticEnergy']?.toDouble() ?? 0.0,
      isAgreed: (map['isAgreed'] ?? map['is_agreed']) == 1,
      timestamp: DateTime.parse(map['timestamp']),
    );
  }

  String toJson() => json.encode(toMap());

  factory Calculation.fromJson(String source) =>
      Calculation.fromMap(json.decode(source));

  @override
  String toString() {
    return 'Calculation(id: $id, mass: $mass, velocity: $velocity, energy: $kineticEnergy, agreed: $isAgreed, timestamp: $timestamp)';
  }
}
