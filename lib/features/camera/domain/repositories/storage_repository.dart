// ============================================================================
//  features/camera/domain/repositories/storage_repository.dart  (Extensión)
//
//  Contrato de dominio para subida de fotos a Firebase Storage.
//  Sigue el mismo patrón Either<Failure, T> que el resto de repositorios.
// ============================================================================

import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';

abstract class StorageRepository {
  /// Sube la foto en [localPath] bajo la carpeta del producto [productId].
  /// Retorna la URL pública de descarga o un [StorageFailure].
  Future<Either<Failure, String>> uploadPhoto(
      String localPath, String productId);
}
