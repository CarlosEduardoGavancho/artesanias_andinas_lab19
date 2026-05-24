// ============================================================================
//  core/errors/failures.dart
//
//  Jerarquía de Failures (Fallos) para manejo funcional de errores.
//  Se usa con el tipo Either<Failure, T> del paquete dartz.
//
//  PATRÓN: En lugar de lanzar excepciones que "revientan" el flujo,
//  los repositorios retornan Either<Failure, T>:
//    - Left(ServerFailure())  → algo salió mal
//    - Right(data)            → éxito con datos
// ============================================================================

import 'package:equatable/equatable.dart';

/// Clase base abstracta para todos los fallos de la aplicación
abstract class Failure extends Equatable {
  final String message;
  const Failure({required this.message});

  @override
  List<Object> get props => [message];
}

/// Fallo en la comunicación con el servidor / API
class ServerFailure extends Failure {
  final int? statusCode;
  const ServerFailure({
    required super.message,
    this.statusCode,
  });

  @override
  List<Object> get props => [message, statusCode ?? 0];
}

/// Fallo de conexión a internet
class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'Sin conexión a internet'});
}

/// Fallo en la base de datos local
class DatabaseFailure extends Failure {
  const DatabaseFailure({required super.message});
}

/// Recurso no encontrado
class NotFoundFailure extends Failure {
  const NotFoundFailure({super.message = 'Recurso no encontrado'});
}

/// Error de autenticación
class AuthFailure extends Failure {
  const AuthFailure({required super.message});
}

/// Error de validación de datos
class ValidationFailure extends Failure {
  final Map<String, String> fieldErrors;
  const ValidationFailure({
    required super.message,
    this.fieldErrors = const {},
  });
}

/// Error desconocido / inesperado
class UnknownFailure extends Failure {
  const UnknownFailure({super.message = 'Error inesperado'});
}

/// Fallo al obtener la ubicación GPS (Lab 17)
class LocationFailure extends Failure {
  const LocationFailure({required super.message});
}

/// Fallo en la gestión de permisos de localización (Lab 17)
class PermissionFailure extends Failure {
  const PermissionFailure({required super.message});
}

/// Fallo al capturar o seleccionar foto (Lab 18)
class CameraFailure extends Failure {
  const CameraFailure({required super.message});
}

/// Fallo en autenticación biométrica (Lab 18)
class BiometricFailure extends Failure {
  const BiometricFailure({required super.message});
}

/// Fallo al subir foto a Firebase Storage (Extensión Lab 18)
class StorageFailure extends Failure {
  const StorageFailure({required super.message});
}

/// Fallo en la comunicación con Gemini / Firebase AI Logic (Lab 19)
class AiChatFailure extends Failure {
  const AiChatFailure({required super.message});
}

/// Fallo al leer/escribir historial de chat en Firestore (Lab 19)
class FirestoreHistoryFailure extends Failure {
  const FirestoreHistoryFailure({required super.message});
}
