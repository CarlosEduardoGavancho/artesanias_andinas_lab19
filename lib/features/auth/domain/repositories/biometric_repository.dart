// ============================================================================
//  features/auth/domain/repositories/biometric_repository.dart  (Lab 18)
//
//  Contrato abstracto del repositorio biométrico.
//  Separa el Domain de la implementación concreta (local_auth).
// ============================================================================

import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';

abstract class BiometricRepository {
  Future<bool> isBiometricAvailable();
  Future<Either<Failure, bool>> authenticateWithBiometrics({
    required String reason,
  });
}
