import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:dartz/dartz.dart';
import 'package:local_auth/local_auth.dart';

import 'package:artesanias_andinas/features/camera/domain/entities/captured_photo_entity.dart';
import 'package:artesanias_andinas/features/camera/domain/repositories/camera_repository.dart';
import 'package:artesanias_andinas/features/camera/domain/usecases/take_photo_usecase.dart';
import 'package:artesanias_andinas/features/camera/domain/usecases/pick_from_gallery_usecase.dart';
import 'package:artesanias_andinas/features/auth/data/datasources/biometric_datasource.dart';
import 'package:artesanias_andinas/core/errors/failures.dart';
import 'package:artesanias_andinas/core/usecases/usecase.dart';

import 'lab18_test.mocks.dart';

@GenerateMocks([
  CameraRepository,
  BiometricDataSource,
])

void main() {

  late MockCameraRepository mockCameraRepo;
  late MockBiometricDataSource mockBioDataSource;

  late TakePhotoUseCase takePhotoUseCase;
  late PickFromGalleryUseCase pickGalleryUseCase;

  final tPhoto = CapturedPhotoEntity(
    localPath: "/tmp/artesania_test.jpg",
    fileSizeBytes: 1024 * 512,
    capturedAt: DateTime(2026, 5, 16),
    source: PhotoSource.camera,
  );

  final tLargePhoto = CapturedPhotoEntity(
    localPath: "/tmp/artesania_large.jpg",
    fileSizeBytes: 1024 * 1024 * 8,
    capturedAt: DateTime(2026, 5, 16),
    source: PhotoSource.camera,
  );

  setUp(() {

    mockCameraRepo = MockCameraRepository();
    mockBioDataSource = MockBiometricDataSource();

    takePhotoUseCase = TakePhotoUseCase(mockCameraRepo);
    pickGalleryUseCase = PickFromGalleryUseCase(mockCameraRepo);

  });

  group('CapturedPhotoEntity', () {

    test('isWithinSizeLimit true', () {

      expect(tPhoto.isWithinSizeLimit, isTrue);

    });

    test('isWithinSizeLimit false', () {

      expect(tLargePhoto.isWithinSizeLimit, isFalse);

    });

    test('isFreshCapture false', () {

      final oldPhoto = CapturedPhotoEntity(
        localPath: "/tmp/old.jpg",
        fileSizeBytes: 1024,
        capturedAt: DateTime.now().subtract(
          const Duration(minutes: 15),
        ),
        source: PhotoSource.gallery,
      );

      expect(oldPhoto.isFreshCapture, isFalse);

    });

  });

  group('TakePhotoUseCase', () {

    test('retorna foto correctamente', () async {

      when(mockCameraRepo.takePhoto())
          .thenAnswer((_) async => Right(tPhoto));

      final result = await takePhotoUseCase(NoParams());

      expect(result, Right(tPhoto));

      verify(mockCameraRepo.takePhoto()).called(1);

    });

    test('retorna CameraFailure', () async {

      const failure = CameraFailure(
        message: 'cancelled',
      );

      when(mockCameraRepo.takePhoto())
          .thenAnswer((_) async => const Left(failure));

      final result = await takePhotoUseCase(NoParams());

      expect(result.isLeft(), isTrue);

    });

    test('pick gallery correcto', () async {

      when(mockCameraRepo.pickFromGallery())
          .thenAnswer((_) async => Right(tPhoto));

      final result = await pickGalleryUseCase(NoParams());

      expect(result, Right(tPhoto));

    });

  });

  group('BiometricDataSource', () {

    test('biometria disponible', () async {

      when(mockBioDataSource.isBiometricAvailable())
          .thenAnswer((_) async => true);

      expect(
        await mockBioDataSource.isBiometricAvailable(),
        isTrue,
      );

    });

    test('biometria no disponible', () async {

      when(mockBioDataSource.isBiometricAvailable())
          .thenAnswer((_) async => false);

      expect(
        await mockBioDataSource.isBiometricAvailable(),
        isFalse,
      );

    });

    test('fingerprint disponible', () async {

      when(mockBioDataSource.getAvailableBiometrics())
          .thenAnswer(
            (_) async => [BiometricType.fingerprint],
          );

      final types =
          await mockBioDataSource.getAvailableBiometrics();

      expect(
        types,
        contains(BiometricType.fingerprint),
      );

    });

    test('authenticate true', () async {

      when(
        mockBioDataSource.authenticate(
          reason: anyNamed("reason"),
        ),
      ).thenAnswer((_) async => true);

      final result =
          await mockBioDataSource.authenticate(
        reason: "Verifica tu identidad",
      );

      expect(result, isTrue);

    });

  });

  group('Permisos cámara', () {

    test('checkCameraPermission true', () async {

      when(mockCameraRepo.checkCameraPermission())
          .thenAnswer((_) async => const Right(true));

      final result =
          await mockCameraRepo.checkCameraPermission();

      expect(result, const Right(true));

    });

    test('requestCameraPermission false', () async {

      when(mockCameraRepo.requestCameraPermission())
          .thenAnswer((_) async => const Right(false));

      final result =
          await mockCameraRepo.requestCameraPermission();

      expect(result, const Right(false));

    });

  });

}