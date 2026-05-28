import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:drift/drift.dart';

import '../../../../core/database/daos/location_history_dao.dart';
import '../../../../core/database/app_database.dart';

import '../models/location_model.dart';

abstract class LocationDataSource {

  /// ===========================================================
  /// Obtener ubicación actual
  /// ===========================================================
  Future<LocationModel> getCurrentLocation();

  /// ===========================================================
  /// Escuchar ubicación en tiempo real
  /// ===========================================================
  Stream<LocationModel> watchLocation();

  /// ===========================================================
  /// Verificar permiso GPS
  /// ===========================================================
  Future<bool> checkPermission();

  /// ===========================================================
  /// Solicitar permiso GPS
  /// ===========================================================
  Future<bool> requestPermission();
}

class LocationDataSourceImpl
    implements LocationDataSource {

  // ===========================================================
  // DAO DRIFT
  // ===========================================================

  final LocationHistoryDao historyDao;

  LocationDataSourceImpl({
    required this.historyDao,
  });

  // ===========================================================
  // VALIDAR GPS Y PERMISOS
  // ===========================================================

  Future<void> _ensurePermission() async {

    // Verificar si GPS está activado
    final serviceEnabled =
        await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {

      throw Exception(
        'GPS desactivado',
      );
    }

    // Verificar permisos actuales
    LocationPermission permission =
        await Geolocator.checkPermission();

    // Si está denegado → solicitar permiso
    if (permission ==
        LocationPermission.denied) {

      permission =
          await Geolocator.requestPermission();
    }

    // Sigue denegado
    if (permission ==
        LocationPermission.denied) {

      throw Exception(
        'Permiso GPS denegado',
      );
    }

    // Denegado permanentemente
    if (permission ==
        LocationPermission.deniedForever) {

      throw Exception(
        'Permiso GPS denegado permanentemente',
      );
    }
  }

  // ===========================================================
  // UBICACIÓN ACTUAL
  // ===========================================================

  @override
  Future<LocationModel>
      getCurrentLocation() async {

    // Validar permisos antes de usar GPS
    await _ensurePermission();

    final position =
        await Geolocator.getCurrentPosition(

      locationSettings:
          const LocationSettings(

        accuracy:
            LocationAccuracy.high,
      ),
    );

    return LocationModel.fromPosition(
      position,
    );
  }

  // ===========================================================
  // TRACKING GPS + GUARDAR EN DRIFT
  // ===========================================================

  @override
  Stream<LocationModel> watchLocation() async* {

    // Validar permisos antes de iniciar tracking
    await _ensurePermission();

    const settings = LocationSettings(

      accuracy:
          LocationAccuracy.high,

      distanceFilter: 10,
    );

    yield* Geolocator.getPositionStream(

      locationSettings: settings,

    ).asyncMap((position) async {

      final model =
          LocationModel.fromPosition(
        position,
      );

      // =======================================================
      // USER FIREBASE
      // =======================================================

      final user =
          FirebaseAuth.instance.currentUser;

      // =======================================================
      // GUARDAR EN DRIFT
      // =======================================================

      if (user != null) {

        await historyDao.insertPosition(

          LocationHistoryTableCompanion.insert(

            userId: user.uid,

            latitude: model.latitude,

            longitude: model.longitude,

            accuracy:
                Value(model.accuracy),

            altitude:
                Value(model.altitude),

            timestamp: model.timestamp,
          ),
        );
      }

      return model;
    });
  }

  // ===========================================================
  // CHECK PERMISSION
  // ===========================================================

  @override
  Future<bool> checkPermission() async {

    final permission =
        await Geolocator.checkPermission();

    return permission ==
            LocationPermission.always ||

        permission ==
            LocationPermission.whileInUse;
  }

  // ===========================================================
  // REQUEST PERMISSION
  // ===========================================================

  @override
  Future<bool> requestPermission() async {

    final permission =
        await Geolocator.requestPermission();

    return permission ==
            LocationPermission.always ||

        permission ==
            LocationPermission.whileInUse;
  }
}