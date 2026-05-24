// ============================================================================
//  features/auth/domain/usecases/authenticate_biometric_usecase.dart (Lab 18)
//
//  Use Case que verifica disponibilidad antes de intentar autenticar.
//  Separa la lógica de negocio de la UI y del DataSource.
// ============================================================================

import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/biometric_repository.dart';

class AuthenticateBiometricParams {
  final String reason;
  const AuthenticateBiometricParams({required this.reason});
}

class AuthenticateBiometricUseCase {
  final BiometricRepository repository;
  AuthenticateBiometricUseCase(this.repository);

  Future<Either<Failure, bool>> call(
      AuthenticateBiometricParams params) async {
    // Verificar disponibilidad antes de intentar autenticar
    final available = await repository.isBiometricAvailable();
    if (!available) {
      return const Left(
        BiometricFailure(
            message: 'Biometría no disponible en este dispositivo'),
      );
    }
    return repository.authenticateWithBiometrics(reason: params.reason);
  }
}
