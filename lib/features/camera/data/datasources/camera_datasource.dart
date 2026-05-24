// ============================================================================
//  features/camera/data/datasources/camera_datasource.dart  (Lab 18)
//
//  Única clase que importa image_picker.
//  La capa Data envuelve el Platform Channel (Pigeon) interno del paquete.
// ============================================================================

import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/captured_photo_model.dart';
import '../../domain/entities/captured_photo_entity.dart';

abstract class CameraDataSource {
  Future<CapturedPhotoModel> takePhoto();
  Future<CapturedPhotoModel> pickFromGallery();
  Future<bool> checkPermission();
  Future<bool> requestPermission();
}

class CameraDataSourceImpl implements CameraDataSource {
  final ImagePicker _picker = ImagePicker();

  // Configuración de calidad y tamaño máximo para el catálogo
  static const double _maxWidth = 1080.0;
  static const double _maxHeight = 1080.0;
  static const int _quality = 85;

  @override
  Future<bool> checkPermission() async {
    final status = await Permission.camera.status;
    return status.isGranted;
  }

  @override
  Future<bool> requestPermission() async {
    final current = await Permission.camera.status;
    if (current.isGranted) return true;
    if (current.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    }
    final result = await Permission.camera.request();
    return result.isGranted;
  }

  @override
  Future<CapturedPhotoModel> takePhoto() async {
    // image_picker usa MethodChannel internamente (Pigeon)
    final XFile? file = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: _maxWidth,
      maxHeight: _maxHeight,
      imageQuality: _quality,
    );
    if (file == null) {
      throw Exception('cancelled: Usuario canceló la captura');
    }
    return CapturedPhotoModel.fromXFile(file, source: PhotoSource.camera);
  }

  @override
  Future<CapturedPhotoModel> pickFromGallery() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: _maxWidth,
      maxHeight: _maxHeight,
      imageQuality: _quality,
    );
    if (file == null) {
      throw Exception('cancelled: Usuario canceló la selección');
    }
    return CapturedPhotoModel.fromXFile(file, source: PhotoSource.gallery);
  }
}
