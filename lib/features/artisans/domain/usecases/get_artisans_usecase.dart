import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart'; // Asegúrate de tener tu clase UseCase base
import '../entities/artisan_entity.dart';
import '../repositories/artisan_repository.dart';

class GetArtisansUseCase implements UseCase<List<ArtisanEntity>, NoParams> {
  final ArtisanRepository repository;

  GetArtisansUseCase(this.repository);

  @override
  Future<Either<Failure, List<ArtisanEntity>>> call(NoParams params) async {
    return await repository.getArtisans();
  }
}