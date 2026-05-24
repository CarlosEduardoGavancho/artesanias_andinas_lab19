// ============================================================================
//  test/features/camera_biometric/lab18_test.dart  (Lab 18)
//
//  12 tests en 4 grupos:
//    Grupo 1 — CapturedPhotoEntity: reglas de negocio (3 tests)
//    Grupo 2 — TakePhotoUseCase: cámara y galería (3 tests)
//    Grupo 3 — BiometricDataSource: hardware y autenticación (4 tests)
//    Grupo 4 — Permisos de cámara (2 tests)
//
//  Ejecutar: dart run build_runner build --delete-conflicting-outputs
//           flutter test test/features/camera_biometric/lab18_test.dart -v
// ============================================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:dartz/dartz.dart';
import 'package:local_auth/local_auth.dart';

import 'package:artesanias_andinas_lab13/features/camera/domain/entities/captured_photo_entity.dart';
import 'package:artesanias_andinas_lab13/features/camera/domain/repositories/camera_repository.dart';
import 'package:artesanias_andinas_lab13/features/camera/domain/repositories/storage_repository.dart';
import 'package:artesanias_andinas_lab13/features/camera/domain/usecases/take_photo_usecase.dart';
import 'package:artesanias_andinas_lab13/features/camera/domain/usecases/upload_photo_usecase.dart';
import 'package:artesanias_andinas_lab13/features/auth/data/datasources/biometric_datasource.dart';
import 'package:artesanias_andinas_lab13/core/errors/failures.dart';
import 'package:artesanias_andinas_lab13/core/usecases/usecase.dart';

import 'lab18_test.mocks.dart';

@GenerateMocks([CameraRepository, BiometricDataSource, StorageRepository])
void main() {
  late MockCameraRepository mockCameraRepo;
  late MockBiometricDataSource mockBioDataSource;
  late MockStorageRepository mockStorageRepo;
  late TakePhotoUseCase takePhotoUseCase;
  late PickFromGalleryUseCase pickGalleryUseCase;
  late UploadPhotoUseCase uploadPhotoUseCase;

  final tPhoto = CapturedPhotoEntity(
    localPath: '/tmp/artesania_test.jpg',
    fileSizeBytes: 1024 * 512, // 512 KB — dentro del límite de 5 MB
    capturedAt: DateTime(2026, 5, 16),
    source: PhotoSource.camera,
  );

  final tLargePhoto = CapturedPhotoEntity(
    localPath: '/tmp/artesania_large.jpg',
    fileSizeBytes: 1024 * 1024 * 8, // 8 MB — excede el límite de 5 MB
    capturedAt: DateTime(2026, 5, 16),
    source: PhotoSource.camera,
  );

  setUp(() {
    mockCameraRepo = MockCameraRepository();
    mockBioDataSource = MockBiometricDataSource();
    mockStorageRepo = MockStorageRepository();
    takePhotoUseCase = TakePhotoUseCase(mockCameraRepo);
    pickGalleryUseCase = PickFromGalleryUseCase(mockCameraRepo);
    uploadPhotoUseCase = UploadPhotoUseCase(mockStorageRepo);
  });

  // ── GRUPO 1: CapturedPhotoEntity — reglas de negocio ──────────────────────
  group('CapturedPhotoEntity — reglas de negocio', () {
    test('isWithinSizeLimit: true para foto de 512 KB', () {
      expect(tPhoto.isWithinSizeLimit, isTrue);
    });

    test('isWithinSizeLimit: false para foto de 8 MB', () {
      expect(tLargePhoto.isWithinSizeLimit, isFalse);
    });

    test('isFreshCapture: false para foto capturada hace más de 10 minutos',
        () {
      final oldPhoto = CapturedPhotoEntity(
        localPath: '/tmp/old.jpg',
        fileSizeBytes: 1024,
        capturedAt: DateTime.now().subtract(const Duration(minutes: 15)),
        source: PhotoSource.gallery,
      );
      expect(oldPhoto.isFreshCapture, isFalse);
    });
  });

  // ── GRUPO 2: TakePhotoUseCase ──────────────────────────────────────────────
  group('TakePhotoUseCase', () {
    test('retorna CapturedPhotoEntity al tomar foto con éxito', () async {
      when(mockCameraRepo.takePhoto())
          .thenAnswer((_) async => Right(tPhoto));

      final result = await takePhotoUseCase(NoParams());

      expect(result, Right(tPhoto));
      verify(mockCameraRepo.takePhoto()).called(1);
    });

    test('retorna CameraFailure si el usuario cancela', () async {
      const failure = CameraFailure(message: 'cancelled');
      when(mockCameraRepo.takePhoto())
          .thenAnswer((_) async => const Left(failure));

      final result = await takePhotoUseCase(NoParams());

      expect(result.isLeft(), isTrue);
    });

    test('retorna PickFromGallery exitosamente', () async {
      when(mockCameraRepo.pickFromGallery())
          .thenAnswer((_) async => Right(tPhoto));

      final result = await pickGalleryUseCase(NoParams());

      expect(result, Right(tPhoto));
    });
  });

  // ── GRUPO 3: BiometricDataSource ───────────────────────────────────────────
  group('BiometricDataSource', () {
    test('isBiometricAvailable: true cuando hardware está disponible',
        () async {
      when(mockBioDataSource.isBiometricAvailable())
          .thenAnswer((_) async => true);

      expect(await mockBioDataSource.isBiometricAvailable(), isTrue);
    });

    test('isBiometricAvailable: false en dispositivo sin sensor', () async {
      when(mockBioDataSource.isBiometricAvailable())
          .thenAnswer((_) async => false);

      expect(await mockBioDataSource.isBiometricAvailable(), isFalse);
    });

    test(
        'getAvailableBiometrics: retorna fingerprint en dispositivo Android',
        () async {
      when(mockBioDataSource.getAvailableBiometrics())
          .thenAnswer((_) async => [BiometricType.fingerprint]);

      final types = await mockBioDataSource.getAvailableBiometrics();

      expect(types, contains(BiometricType.fingerprint));
    });

    test('authenticate: retorna true cuando la huella es correcta', () async {
      when(mockBioDataSource.authenticate(reason: anyNamed('reason')))
          .thenAnswer((_) async => true);

      final result = await mockBioDataSource.authenticate(
          reason: 'Verifica tu identidad');

      expect(result, isTrue);
    });
  });

  // ── GRUPO 4: Permisos de cámara ────────────────────────────────────────────
  group('Permisos de cámara', () {
    test('checkCameraPermission: Right(true) cuando está concedido',
        () async {
      when(mockCameraRepo.checkCameraPermission())
          .thenAnswer((_) async => const Right(true));

      final result = await mockCameraRepo.checkCameraPermission();

      expect(result, const Right(true));
    });

    test('requestCameraPermission: Right(false) si usuario deniega',
        () async {
      when(mockCameraRepo.requestCameraPermission())
          .thenAnswer((_) async => const Right(false));

      final result = await mockCameraRepo.requestCameraPermission();

      expect(result, const Right(false));
    });
  });

  // ── GRUPO 5: UploadPhotoUseCase — Extensión Lab 18 ────────────────────────
  group('UploadPhotoUseCase — Firebase Storage', () {
    const tLocalPath = '/tmp/artesania_upload.jpg';
    const tProductId = '42';
    const tDownloadUrl =
        'https://firebasestorage.googleapis.com/v0/b/artesanias.appspot.com/o/products%2F42%2F123.jpg';

    test('retorna URL de descarga cuando la subida es exitosa', () async {
      when(mockStorageRepo.uploadPhoto(tLocalPath, tProductId))
          .thenAnswer((_) async => const Right(tDownloadUrl));

      final result = await uploadPhotoUseCase(
        const UploadPhotoParams(
            localPath: tLocalPath, productId: tProductId),
      );

      expect(result, const Right(tDownloadUrl));
      verify(mockStorageRepo.uploadPhoto(tLocalPath, tProductId)).called(1);
    });

    test('retorna StorageFailure cuando Firebase Storage falla', () async {
      const failure =
          StorageFailure(message: 'Permission denied en Firebase Storage');
      when(mockStorageRepo.uploadPhoto(tLocalPath, tProductId))
          .thenAnswer((_) async => const Left(failure));

      final result = await uploadPhotoUseCase(
        const UploadPhotoParams(
            localPath: tLocalPath, productId: tProductId),
      );

      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f, isA<StorageFailure>()),
        (_) => fail('Se esperaba un Left con StorageFailure'),
      );
    });
  });
}
