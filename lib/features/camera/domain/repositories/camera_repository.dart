// ============================================================================
//  features/camera/domain/repositories/camera_repository.dart  (Lab 18)
//
//  Contrato abstracto del repositorio de cámara.
//  La capa Domain solo conoce esta interfaz, nunca la implementación concreta.
// ============================================================================

import 'package:dartz/dartz.dart';
import '../entities/captured_photo_entity.dart';
import '../../../../core/errors/failures.dart';

abstract class CameraRepository {
  Future<Either<Failure, CapturedPhotoEntity>> takePhoto();
  Future<Either<Failure, CapturedPhotoEntity>> pickFromGallery();
  Future<Either<Failure, bool>> checkCameraPermission();
  Future<Either<Failure, bool>> requestCameraPermission();
}
