import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/usecases/get_current_location_usecase.dart';
import '../../domain/usecases/watch_location_usecase.dart';
import '../../../../core/usecases/usecase.dart';

/// =========================================================================
/// ESTADO DEL GPS
/// =========================================================================
class LocationState {

  final bool loading;
  final LocationEntity? currentLocation;
  final List<LocationEntity> locationHistory;
  final String? errorMessage;
  final bool permissionGranted;

  const LocationState({
    this.loading = false,
    this.currentLocation,
    this.locationHistory = const [],
    this.errorMessage,
    this.permissionGranted = false,
  });

  LocationState copyWith({
    bool? loading,
    LocationEntity? currentLocation,
    List<LocationEntity>? locationHistory,
    String? errorMessage,
    bool? permissionGranted,
  }) {
    return LocationState(
      loading: loading ?? this.loading,
      currentLocation:
          currentLocation ?? this.currentLocation,
      locationHistory:
          locationHistory ?? this.locationHistory,
      errorMessage: errorMessage,
      permissionGranted:
          permissionGranted ?? this.permissionGranted,
    );
  }
}

/// =========================================================================
/// CONTROLLER GPS
/// =========================================================================
class LocationController
    extends StateNotifier<LocationState> {

  final GetCurrentLocationUseCase
      getCurrentLocationUseCase;

  final WatchLocationUseCase
      watchLocationUseCase;

  StreamSubscription? _locationSubscription;

  LocationController({
    required this.getCurrentLocationUseCase,
    required this.watchLocationUseCase,
  }) : super(const LocationState());

  /// Obtener ubicación actual
  Future<void> getCurrentLocation() async {

    state = state.copyWith(
      loading: true,
      errorMessage: null,
    );

    final result =
        await getCurrentLocationUseCase(NoParams());

    result.fold(

      (failure) {

        state = state.copyWith(
          loading: false,
          errorMessage: failure.message,
        );
      },

      (location) {

        state = state.copyWith(
          loading: false,
          currentLocation: location,
          locationHistory: [
            ...state.locationHistory,
            location,
          ],
        );
      },
    );
  }

  /// Escuchar tracking GPS
  void startTracking() {

    _locationSubscription?.cancel();

    _locationSubscription =
        watchLocationUseCase().listen(

      (result) {

        result.fold(

          (failure) {

            state = state.copyWith(
              errorMessage: failure.message,
            );
          },

          (location) {

            state = state.copyWith(
              currentLocation: location,
              locationHistory: [
                ...state.locationHistory,
                location,
              ],
            );
          },
        );
      },
    );
  }

  /// Detener tracking
  void stopTracking() {
    _locationSubscription?.cancel();
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    super.dispose();
  }
}