import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/location_entity.dart';

abstract class LocationRepository {

  /// Obtener ubicación actual una sola vez
  Future<Either<Failure, LocationEntity>>
      getCurrentLocation();

  /// Escuchar ubicación en tiempo real
  Stream<Either<Failure, LocationEntity>>
      watchLocation();

  /// Verificar si el permiso ya fue concedido
  Future<Either<Failure, bool>>
      checkLocationPermission();

  /// Solicitar permiso GPS al usuario
  Future<Either<Failure, bool>>
      requestLocationPermission();
}