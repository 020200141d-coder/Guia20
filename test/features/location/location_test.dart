import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:dartz/dartz.dart';

import 'package:artesanias_andinas/core/errors/failures.dart';
import 'package:artesanias_andinas/core/usecases/usecase.dart';

import 'package:artesanias_andinas/features/location/domain/entities/location_entity.dart';

import 'package:artesanias_andinas/features/location/domain/repositories/location_repository.dart';

import 'package:artesanias_andinas/features/location/domain/usecases/get_current_location_usecase.dart';

import 'package:artesanias_andinas/features/location/domain/usecases/watch_location_usecase.dart';

import 'location_test.mocks.dart';

@GenerateMocks([LocationRepository])

void main() {

  late MockLocationRepository mockRepo;

  late GetCurrentLocationUseCase
      getCurrentUseCase;

  late WatchLocationUseCase
      watchUseCase;

  final tLocation = LocationEntity(
    latitude: -13.5319,
    longitude: -71.9675,
    accuracy: 12.5,
    altitude: 3399.0,
    speed: 0.0,
    timestamp: DateTime.now(),
  );

  setUp(() {

    mockRepo = MockLocationRepository();

    getCurrentUseCase =
        GetCurrentLocationUseCase(mockRepo);

    watchUseCase =
        WatchLocationUseCase(mockRepo);
  });

  group('LocationEntity', () {

    test('isAccurate true', () {

      expect(
        tLocation.isAccurate,
        true,
      );
    });

    test('isAccurate false', () {

      final loc = LocationEntity(
        latitude: 0,
        longitude: 0,
        accuracy: 120,
        timestamp: DateTime.now(),
      );

      expect(
        loc.isAccurate,
        false,
      );
    });

    test('isFresh true', () {

      final loc = LocationEntity(
        latitude: 0,
        longitude: 0,
        timestamp: DateTime.now()
            .subtract(
          const Duration(minutes: 2),
        ),
      );

      expect(
        loc.isFresh,
        true,
      );
    });

    test('isFresh false', () {

      final loc = LocationEntity(
        latitude: 0,
        longitude: 0,
        timestamp: DateTime.now()
            .subtract(
          const Duration(minutes: 10),
        ),
      );

      expect(
        loc.isFresh,
        false,
      );
    });
  });

  group(
    'GetCurrentLocationUseCase',
    () {

      test(
        'retorna entidad',
        () async {

          when(
            mockRepo.getCurrentLocation(),
          ).thenAnswer(
            (_) async => Right(tLocation),
          );

          final result =
              await getCurrentUseCase(
            NoParams(),
          );

          expect(
            result,
            Right(tLocation),
          );
        },
      );
    },
  );
}