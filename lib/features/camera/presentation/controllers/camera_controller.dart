// ============================================================================
//  features/camera/presentation/controllers/camera_controller.dart
//  Lab 18 + Extensión: estados de captura y subida a Firebase Storage.
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/captured_photo_entity.dart';
import '../../domain/usecases/take_photo_usecase.dart';
import '../../domain/usecases/upload_photo_usecase.dart';

enum CameraStatus {
  idle,
  requesting,
  capturing,
  success,
  uploading,  // subiendo a Firebase Storage
  uploaded,   // URL disponible en [uploadedUrl]
  error,
  cancelled,
}

class CameraState {
  final CameraStatus status;
  final CapturedPhotoEntity? photo;
  final String? errorMessage;
  final String? uploadedUrl; // URL pública devuelta por Storage

  const CameraState({
    this.status = CameraStatus.idle,
    this.photo,
    this.errorMessage,
    this.uploadedUrl,
  });

  CameraState copyWith({
    CameraStatus? status,
    CapturedPhotoEntity? photo,
    String? errorMessage,
    String? uploadedUrl,
  }) =>
      CameraState(
        status: status ?? this.status,
        photo: photo ?? this.photo,
        errorMessage: errorMessage ?? this.errorMessage,
        uploadedUrl: uploadedUrl ?? this.uploadedUrl,
      );
}

class CameraNotifier extends StateNotifier<CameraState> {
  final TakePhotoUseCase _takePhoto;
  final PickFromGalleryUseCase _pickGallery;
  final UploadPhotoUseCase _uploadPhoto;

  CameraNotifier(this._takePhoto, this._pickGallery, this._uploadPhoto)
      : super(const CameraState());

  Future<void> takePhoto() async {
    state = state.copyWith(status: CameraStatus.capturing);
    final result = await _takePhoto(NoParams());
    result.fold(
      (f) => state = state.copyWith(
          status: CameraStatus.error, errorMessage: f.message),
      (photo) {
        if (!photo.isWithinSizeLimit) {
          state = state.copyWith(
            status: CameraStatus.error,
            errorMessage: 'La foto supera 5 MB. Intenta con menor resolución.',
          );
          return;
        }
        state = state.copyWith(status: CameraStatus.success, photo: photo);
      },
    );
  }

  Future<void> pickFromGallery() async {
    state = state.copyWith(status: CameraStatus.capturing);
    final result = await _pickGallery(NoParams());
    result.fold(
      (f) => state = state.copyWith(
        status: f.message.contains('cancelled')
            ? CameraStatus.cancelled
            : CameraStatus.error,
        errorMessage: f.message,
      ),
      (photo) =>
          state = state.copyWith(status: CameraStatus.success, photo: photo),
    );
  }

  /// Sube la foto capturada a Firebase Storage.
  /// [productId] se usa para organizar las imágenes en el bucket.
  Future<void> uploadPhoto(String productId) async {
    final photo = state.photo;
    if (photo == null) return;

    state = state.copyWith(status: CameraStatus.uploading);

    final result = await _uploadPhoto(
      UploadPhotoParams(localPath: photo.localPath, productId: productId),
    );

    result.fold(
      (f) => state = state.copyWith(
          status: CameraStatus.error, errorMessage: f.message),
      (url) => state = state.copyWith(
          status: CameraStatus.uploaded, uploadedUrl: url),
    );
  }

  void reset() => state = const CameraState();
}

final cameraProvider =
    StateNotifierProvider.autoDispose<CameraNotifier, CameraState>(
  (ref) => CameraNotifier(
    sl<TakePhotoUseCase>(),
    sl<PickFromGalleryUseCase>(),
    sl<UploadPhotoUseCase>(),
  ),
);
