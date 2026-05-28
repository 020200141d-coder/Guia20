import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';

import '../entities/location_entity.dart';
import '../repositories/location_repository.dart';

class WatchLocationUseCase {

  final LocationRepository repository;

  WatchLocationUseCase(this.repository);

  Stream<Either<Failure, LocationEntity>>
      call() {

    return repository.watchLocation();
  }
}