import 'package:flutter_test/flutter_test.dart';

import 'package:drift/native.dart';
import 'package:drift/drift.dart';

import 'package:artesanias_andinas/core/database/app_database.dart';

import 'package:artesanias_andinas/core/database/daos/location_history_dao.dart';

import 'package:artesanias_andinas/core/database/tables/app_tables.dart';

void main() {

  late AppDatabase database;

  late LocationHistoryDao dao;

  // =========================================================
  // CONFIGURACIÓN TEST
  // =========================================================

  setUp(() {

    database = AppDatabase.forTesting(

      NativeDatabase.memory(),
    );

    dao = LocationHistoryDao(database);
  });

  // =========================================================
  // CERRAR DB
  // =========================================================

  tearDown(() async {

    await database.close();
  });

  // =========================================================
  // TEST 1
  // INSERTAR POSICIÓN
  // =========================================================

  test(
    'Debe insertar una posición GPS en Drift',
    () async {

      await dao.insertPosition(

        LocationHistoryTableCompanion.insert(

          userId: 'user_001',

          latitude: -12.0464,

          longitude: -77.0428,

          accuracy: const Value(5),

          altitude: const Value(120),

          timestamp: DateTime.now(),
        ),
      );

      final result =
          await dao.watchHistory('user_001').first;

      expect(result.length, 1);

      expect(result.first.latitude, -12.0464);

      expect(result.first.longitude, -77.0428);
    },
  );

  // =========================================================
  // TEST 2
  // RECUPERAR HISTORIAL
  // =========================================================

  test(
    'Debe recuperar historial GPS por usuario',
    () async {

      await dao.insertPosition(

        LocationHistoryTableCompanion.insert(

          userId: 'user_001',

          latitude: -12.1,

          longitude: -77.1,

          timestamp: DateTime.now(),
        ),
      );

      await dao.insertPosition(

        LocationHistoryTableCompanion.insert(

          userId: 'user_001',

          latitude: -12.2,

          longitude: -77.2,

          timestamp: DateTime.now(),
        ),
      );

      final history =
          await dao.watchHistory('user_001').first;

      expect(history.length, 2);
    },
  );
}