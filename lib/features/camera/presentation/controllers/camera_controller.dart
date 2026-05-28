import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/usecases/usecase.dart';

import '../../domain/entities/captured_photo_entity.dart';
import '../../domain/usecases/take_photo_usecase.dart';
import '../../domain/usecases/pick_from_gallery_usecase.dart';

// Estados posibles de cámara
enum CameraStatus {
  idle,
  requesting,
  capturing,
  success,
  error,
  cancelled,
}

class CameraState {
  final CameraStatus status;
  final CapturedPhotoEntity? photo;
  final String? errorMessage;

  const CameraState({
    this.status = CameraStatus.idle,
    this.photo,
    this.errorMessage,
  });

  CameraState copyWith({
    CameraStatus? status,
    CapturedPhotoEntity? photo,
    String? errorMessage,
  }) {
    return CameraState(
      status: status ?? this.status,
      photo: photo ?? this.photo,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class CameraNotifier extends StateNotifier<CameraState> {
  final TakePhotoUseCase _takePhoto;
  final PickFromGalleryUseCase _pickGallery;

  CameraNotifier(
    this._takePhoto,
    this._pickGallery,
  ) : super(const CameraState());

  Future<void> takePhoto() async {
    state = state.copyWith(
      status: CameraStatus.capturing,
    );

    final result = await _takePhoto(NoParams());

    result.fold(
      (failure) {
        state = state.copyWith(
          status: CameraStatus.error,
          errorMessage: failure.message,
        );
      },
      (photo) {
        // Validación de negocio
        if (!photo.isWithinSizeLimit) {
          state = state.copyWith(
            status: CameraStatus.error,
            errorMessage:
                "La foto supera 5 MB.",
          );

          return;
        }

        state = state.copyWith(
          status: CameraStatus.success,
          photo: photo,
        );
      },
    );
  }

  Future<void> pickFromGallery() async {
    state = state.copyWith(
      status: CameraStatus.capturing,
    );

    final result = await _pickGallery(NoParams());

    result.fold(
      (failure) {
        state = state.copyWith(
          status: failure.message.contains("cancelled")
              ? CameraStatus.cancelled
              : CameraStatus.error,
          errorMessage: failure.message,
        );
      },
      (photo) {
        state = state.copyWith(
          status: CameraStatus.success,
          photo: photo,
        );
      },
    );
  }

  void reset() {
    state = const CameraState();
  }
}

final cameraProvider =
    StateNotifierProvider.autoDispose<
        CameraNotifier,
        CameraState>(
  (ref) => CameraNotifier(
    sl<TakePhotoUseCase>(),
    sl<PickFromGalleryUseCase>(),
  ),
);