import 'package:equatable/equatable.dart';

class LocationEntity extends Equatable {
  final double latitude;
  final double longitude;
  final double? accuracy;
  final double? altitude;
  final double? speed;
  final DateTime timestamp;

  const LocationEntity({
    required this.latitude,
    required this.longitude,
    this.accuracy,
    this.altitude,
    this.speed,
    required this.timestamp,
  });

  // Regla de negocio: ¿la ubicación es suficientemente precisa?
  bool get isAccurate => accuracy != null && accuracy! <= 50.0;

  // Regla de negocio: ¿la ubicación es reciente (< 5 minutos)?
  bool get isFresh {
    final diff = DateTime.now().difference(timestamp);
    return diff.inMinutes < 5;
  }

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

  @override
  List<Object?> get props =>
      [latitude, longitude, accuracy, altitude, speed, timestamp];
}
