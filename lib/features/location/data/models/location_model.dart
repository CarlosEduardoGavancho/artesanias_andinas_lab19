import 'package:geolocator/geolocator.dart';

import '../../domain/entities/location_entity.dart';

// DTO: convierte Position de geolocator a LocationEntity del Domain
class LocationModel extends LocationEntity {
  const LocationModel({
    required super.latitude,
    required super.longitude,
    super.accuracy,
    super.altitude,
    super.speed,
    required super.timestamp,
  });

  // Constructor factory: Position (geolocator) → LocationModel
  factory LocationModel.fromPosition(Position pos) => LocationModel(
        latitude: pos.latitude,
        longitude: pos.longitude,
        accuracy: pos.accuracy,
        altitude: pos.altitude,
        speed: pos.speed,
        timestamp: pos.timestamp,
      );
}
