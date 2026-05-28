import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/location_repository.dart';
import '../datasources/location_datasource.dart';

class LocationRepositoryImpl implements LocationRepository {

  final LocationDataSource dataSource;

  LocationRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, LocationEntity>>
      getCurrentLocation() async {

    try {

      final location =
          await dataSource.getCurrentLocation();

      return Right(location);

    } catch (e) {

      return Left(
        LocationFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Stream<Either<Failure, LocationEntity>>
      watchLocation() async* {

    try {

      await for (final location
          in dataSource.watchLocation()) {

        yield Right(location);
      }

    } catch (e) {

      yield Left(
        LocationFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, bool>>
      checkLocationPermission() async {

    try {

      final result =
          await dataSource.checkPermission();

      return Right(result);

    } catch (e) {

      return Left(
        LocationFailure(
          message: e.toString(),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, bool>>
      requestLocationPermission() async {

    try {

      final result =
          await dataSource.requestPermission();

      return Right(result);

    } catch (e) {

      return Left(
        LocationFailure(
          message: e.toString(),
        ),
      );
    }
  }
}