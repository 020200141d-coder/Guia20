import 'package:equatable/equatable.dart';

class LocationEntity extends Equatable {
  final double latitude;
  final double longitude;
  final double? accuracy; // Precisión en metros
  final double? altitude; // Altitud útil en zonas andinas
  final double? speed; // Velocidad en m/s
  final DateTime timestamp; // Momento de captura

  const LocationEntity({
    required this.latitude,
    required this.longitude,
    this.accuracy,
    this.altitude,
    this.speed,
    required this.timestamp,
  });

  // Regla de negocio: GPS suficientemente preciso
  bool get isAccurate =>
      accuracy != null && accuracy! <= 50.0;

  // Regla de negocio: ubicación reciente (< 5 min)
  bool get isFresh {
    final diff = DateTime.now().difference(timestamp);
    return diff.inMinutes < 5;
  }

  @override
  List<Object?> get props => [
        latitude,
        longitude,
        accuracy,
        altitude,
        speed,
        timestamp,
      ];

  LocationEntity copyWith({
    double? latitude,
    double? longitude,
    double? accuracy,
    double? altitude,
    double? speed,
    DateTime? timestamp,
  }) {
    return LocationEntity(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracy: accuracy ?? this.accuracy,
      altitude: altitude ?? this.altitude,
      speed: speed ?? this.speed,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}