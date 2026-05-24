import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/location_entity.dart';
import '../repositories/location_repository.dart';

// WatchLocationUseCase no usa el UseCase base porque devuelve Stream
class WatchLocationUseCase {
  final LocationRepository repository;

  WatchLocationUseCase(this.repository);

  Stream<Either<Failure, LocationEntity>> call() =>
      repository.watchLocation();
}
