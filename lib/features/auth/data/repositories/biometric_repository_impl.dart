// ============================================================================
//  features/auth/data/repositories/biometric_repository_impl.dart  (Lab 18)
//
//  Implementación concreta de BiometricRepository.
//  Delega al BiometricDataSource y convierte excepciones en Either.
// ============================================================================

import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/biometric_repository.dart';
import '../datasources/biometric_datasource.dart';

class BiometricRepositoryImpl implements BiometricRepository {
  final BiometricDataSource dataSource;
  BiometricRepositoryImpl(this.dataSource);

  @override
  Future<bool> isBiometricAvailable() =>
      dataSource.isBiometricAvailable();

  @override
  Future<Either<Failure, bool>> authenticateWithBiometrics({
    required String reason,
  }) async {
    try {
      final result = await dataSource.authenticate(reason: reason);
      return Right(result);
    } catch (e) {
      return Left(BiometricFailure(message: e.toString()));
    }
  }
}
