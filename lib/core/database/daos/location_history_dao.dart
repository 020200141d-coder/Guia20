import 'package:drift/drift.dart';

import '../app_database.dart';

part 'location_history_dao.g.dart';

@DriftAccessor(
  tables: [LocationHistoryTable],
)
class LocationHistoryDao
    extends DatabaseAccessor<AppDatabase>
    with _$LocationHistoryDaoMixin {

  LocationHistoryDao(super.db);

  // =========================================================
  // INSERTAR POSICIÓN
  // =========================================================

  Future<void> insertPosition(
    LocationHistoryTableCompanion entry,
  ) async {

    await into(
      locationHistoryTable,
    ).insert(entry);
  }

  // =========================================================
  // STREAM HISTORIAL
  // =========================================================

  Stream<List<LocationHistoryTableData>>
      watchHistory(
    String userId,
  ) {

    return (
      select(locationHistoryTable)

        ..where(
          (tbl) => tbl.userId.equals(userId),
        )

        ..orderBy([
          (t) => OrderingTerm.desc(
                t.timestamp,
              ),
        ])
    ).watch();
  }

  // =========================================================
  // LIMPIAR HISTORIAL
  // =========================================================

  Future<void> clearHistory(
    String userId,
  ) async {

    await (
      delete(locationHistoryTable)

        ..where(
          (tbl) => tbl.userId.equals(userId),
        )
    ).go();
  }
}