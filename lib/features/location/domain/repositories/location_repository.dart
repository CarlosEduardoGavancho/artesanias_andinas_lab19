import 'package:dartz/dartz.dart';

import '../entities/location_entity.dart';
import '../../../../core/errors/failures.dart';

abstract class LocationRepository {
  // Obtener ubicación actual UNA sola vez
  Future<Either<Failure, LocationEntity>> getCurrentLocation();

  // Stream de ubicaciones en tiempo real (tracking)
  Stream<Either<Failure, LocationEntity>> watchLocation();

  // Verificar si el permiso de localización está concedido
  Future<Either<Failure, bool>> checkLocationPermission();

  // Solicitar el permiso al usuario
  Future<Either<Failure, bool>> requestLocationPermission();
}
