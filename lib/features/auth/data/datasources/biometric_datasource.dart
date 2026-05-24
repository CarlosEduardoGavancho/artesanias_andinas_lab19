// ============================================================================
//  features/auth/data/datasources/biometric_datasource.dart  (Lab 18)
//
//  Única clase que importa local_auth.
//  Tres responsabilidades: verificar soporte hardware, verificar
//  tipos disponibles y ejecutar la autenticación biométrica.
//
//  Requiere FlutterFragmentActivity en Android (ver MainActivity.kt).
// ============================================================================

import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth/error_codes.dart' as auth_error;

abstract class BiometricDataSource {
  Future<bool> isBiometricAvailable();
  Future<List<BiometricType>> getAvailableBiometrics();
  Future<bool> authenticate({required String reason});
}

class BiometricDataSourceImpl implements BiometricDataSource {
  final LocalAuthentication _auth = LocalAuthentication();

  @override
  Future<bool> isBiometricAvailable() async {
    // canCheckBiometrics: el hardware soporta biometría
    // isDeviceSupported: el dispositivo tiene algún método de seguridad
    final canCheck = await _auth.canCheckBiometrics;
    final isSupported = await _auth.isDeviceSupported();
    return canCheck && isSupported;
  }

  @override
  Future<List<BiometricType>> getAvailableBiometrics() async {
    // Retorna: [BiometricType.fingerprint, BiometricType.face, ...]
    return await _auth.getAvailableBiometrics();
  }

  @override
  Future<bool> authenticate({required String reason}) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          // biometricOnly: false → si la huella falla N veces, el SO
          // muestra PIN/patrón como respaldo (recomendado para artesanos
          // que trabajan con arcilla o tela y tienen dedos húmedos).
          biometricOnly: false,
          // stickyAuth: fuerza re-autenticación aunque el dispositivo
          // ya esté desbloqueado.
          stickyAuth: true,
        ),
      );
    } on PlatformException catch (e) {
      if (e.code == auth_error.notAvailable ||
          e.code == auth_error.notEnrolled) {
        return false;
      }
      if (e.code == auth_error.lockedOut ||
          e.code == auth_error.permanentlyLockedOut) {
        throw Exception('Biometría bloqueada. Usa tu PIN.');
      }
      rethrow;
    }
  }
}
