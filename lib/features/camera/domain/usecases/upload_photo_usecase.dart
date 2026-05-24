// ============================================================================
//  features/camera/domain/usecases/upload_photo_usecase.dart  (Extensión)
//
//  Caso de uso: Sube la foto capturada a Firebase Storage y devuelve la URL.
//  Recibe UploadPhotoParams (localPath + productId) → Either<Failure, String>.
// ============================================================================

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/storage_repository.dart';

/// Parámetros para la subida de foto
class UploadPhotoParams extends Equatable {
  final String localPath;
  final String productId;

  const UploadPhotoParams({
    required this.localPath,
    required this.productId,
  });

  @override
  List<Object> get props => [localPath, productId];
}

/// Sube la foto al bucket de Firebase Storage.
/// Retorna la URL pública de descarga si tiene éxito, o [StorageFailure].
class UploadPhotoUseCase implements UseCase<String, UploadPhotoParams> {
  final StorageRepository repository;

  UploadPhotoUseCase(this.repository);

  @override
  Future<Either<Failure, String>> call(UploadPhotoParams params) {
    return repository.uploadPhoto(params.localPath, params.productId);
  }
}
