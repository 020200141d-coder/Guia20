import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/location_entity.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/location_history_dao.dart';

import '../../data/datasources/location_datasource.dart';
import '../../data/repositories/location_repository_impl.dart';

import '../../domain/repositories/location_repository.dart';

import '../../domain/usecases/get_current_location_usecase.dart';
import '../../domain/usecases/watch_location_usecase.dart';

import 'location_controller.dart';

/// =========================================================================
/// DAO DRIFT
/// =========================================================================

final locationHistoryDaoProvider =
    Provider<LocationHistoryDao>((ref) {

  final db = AppDatabase();

  return LocationHistoryDao(db);
});

/// =========================================================================
/// DATASOURCE
/// =========================================================================

final locationDataSourceProvider =
    Provider<LocationDataSource>((ref) {

  final historyDao =
      ref.watch(locationHistoryDaoProvider);

  return LocationDataSourceImpl(
    historyDao: historyDao,
  );
});

/// =========================================================================
/// REPOSITORY
/// =========================================================================

final locationRepositoryProvider =
    Provider<LocationRepository>((ref) {

  final dataSource =
      ref.watch(locationDataSourceProvider);

  return LocationRepositoryImpl(
    dataSource,
  );
});

/// =========================================================================
/// USECASES
/// =========================================================================

final getCurrentLocationUseCaseProvider =
    Provider<GetCurrentLocationUseCase>((ref) {

  final repository =
      ref.watch(locationRepositoryProvider);

  return GetCurrentLocationUseCase(
    repository,
  );
});

final watchLocationUseCaseProvider =
    Provider<WatchLocationUseCase>((ref) {

  final repository =
      ref.watch(locationRepositoryProvider);

  return WatchLocationUseCase(
    repository,
  );
});

/// =========================================================================
/// CONTROLLER
/// =========================================================================

final locationControllerProvider =
    StateNotifierProvider<
      LocationController,
      LocationState
    >((ref) {

  final getCurrentLocationUseCase =
      ref.watch(
        getCurrentLocationUseCaseProvider,
      );

  final watchLocationUseCase =
      ref.watch(
        watchLocationUseCaseProvider,
      );

  return LocationController(

    getCurrentLocationUseCase:
        getCurrentLocationUseCase,

    watchLocationUseCase:
        watchLocationUseCase,
  );
});

/// =========================================================================
/// HISTORIAL GPS DESDE DRIFT
/// =========================================================================

final locationHistoryDriftProvider =
    StreamProvider<List<LocationEntity>>((ref) {

  // =========================================================
  // USUARIO FIREBASE
  // =========================================================

  final user =
      FirebaseAuth.instance.currentUser;

  // =========================================================
  // SI NO HAY USUARIO
  // =========================================================

  if (user == null) {

    return Stream.value([]);
  }

  // =========================================================
  // DAO DRIFT
  // =========================================================

  final dao =
      ref.watch(locationHistoryDaoProvider);

  // =========================================================
  // ESCUCHAR HISTORIAL
  // =========================================================

  return dao.watchHistory(user.uid).map(

    (rows) {

      return rows.map((row) {

        return LocationEntity(

          latitude: row.latitude,

          longitude: row.longitude,

          accuracy: row.accuracy,

          altitude: row.altitude,

          speed: 0,

          timestamp: row.timestamp,
        );

      }).toList();
    },
  );
});