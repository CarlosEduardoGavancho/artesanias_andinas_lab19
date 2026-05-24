// ============================================================================
//  features/camera/data/repositories/storage_repository_impl.dart  (Extensión)
//
//  Implementación del StorageRepository.
//  Envuelve el DataSource en try/catch → Either<Failure, T>.
// ============================================================================

import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/storage_repository.dart';
import '../datasources/storage_datasource.dart';

class StorageRepositoryImpl implements StorageRepository {
  final StorageDataSource _dataSource;

  StorageRepositoryImpl(this._dataSource);

  @override
  Future<Either<Failure, String>> uploadPhoto(
      String localPath, String productId) async {
    try {
      final url = await _dataSource.uploadPhoto(localPath, productId);
      return Right(url);
    } catch (e) {
      return Left(StorageFailure(message: e.toString()));
    }
  }
}
