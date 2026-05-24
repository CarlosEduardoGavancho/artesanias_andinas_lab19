// ============================================================================
//  features/auth/presentation/controllers/biometric_controller.dart (Lab 18)
//
//  StateNotifier con enum detallado de estados biométricos.
//  Verifica disponibilidad automáticamente al inicializar.
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import '../../../../core/di/injection_container.dart';
import '../../data/datasources/biometric_datasource.dart';
import '../../domain/usecases/authenticate_biometric_usecase.dart';

enum BiometricStatus {
  checking,
  unavailable,
  available,
  authenticating,
  success,
  failed,
  locked,
}

class BiometricState {
  final BiometricStatus status;
  final List<BiometricType> availableTypes;
  final String? errorMessage;

  const BiometricState({
    this.status = BiometricStatus.checking,
    this.availableTypes = const [],
    this.errorMessage,
  });

  BiometricState copyWith({
    BiometricStatus? status,
    List<BiometricType>? availableTypes,
    String? errorMessage,
  }) =>
      BiometricState(
        status: status ?? this.status,
        availableTypes: availableTypes ?? this.availableTypes,
        errorMessage: errorMessage ?? this.errorMessage,
      );
}

class BiometricNotifier extends StateNotifier<BiometricState> {
  final BiometricDataSource _dataSource;
  final AuthenticateBiometricUseCase _authenticate;

  BiometricNotifier(this._dataSource, this._authenticate)
      : super(const BiometricState()) {
    _checkAvailability();
  }

  Future<void> _checkAvailability() async {
    final available = await _dataSource.isBiometricAvailable();
    if (!available) {
      state = state.copyWith(status: BiometricStatus.unavailable);
      return;
    }
    final types = await _dataSource.getAvailableBiometrics();
    state = state.copyWith(
      status: BiometricStatus.available,
      availableTypes: types,
    );
  }

  Future<void> authenticate() async {
    state = state.copyWith(status: BiometricStatus.authenticating);
    const params = AuthenticateBiometricParams(
      reason: 'Verifica tu identidad para acceder a Artesanías Andinas',
    );
    final result = await _authenticate(params);
    result.fold(
      (f) => state = state.copyWith(
          status: BiometricStatus.failed, errorMessage: f.message),
      (success) => state = state.copyWith(
        status: success ? BiometricStatus.success : BiometricStatus.failed,
      ),
    );
  }
}

final biometricProvider =
    StateNotifierProvider<BiometricNotifier, BiometricState>(
  (ref) => BiometricNotifier(
    sl<BiometricDataSource>(),
    sl<AuthenticateBiometricUseCase>(),
  ),
);
