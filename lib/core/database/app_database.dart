import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/app_tables.dart';

import 'daos/products_dao.dart';
import 'daos/artisans_dao.dart';
import 'daos/favorites_dao.dart';
import 'daos/sync_queue_dao.dart';

// =============================================================
// LAB 17 — GPS HISTORY
// =============================================================

import 'daos/location_history_dao.dart';

part 'app_database.g.dart';

// ===============================================================
// TABLA HISTORIAL GPS — LAB 17
// ===============================================================

class LocationHistoryTable extends Table {

  IntColumn get id =>
      integer().autoIncrement()();

  TextColumn get userId =>
      text()();

  RealColumn get latitude =>
      real()();

  RealColumn get longitude =>
      real()();

  RealColumn get accuracy =>
      real().nullable()();

  RealColumn get altitude =>
      real().nullable()();

  DateTimeColumn get timestamp =>
      dateTime()();
}

@DriftDatabase(

  tables: [

    Products,
    Artisans,
    Favorites,
    SyncQueue,
    CachedUsers,

    // =========================================================
    // LAB 17 — GPS HISTORY
    // =========================================================

    LocationHistoryTable,
  ],

  daos: [

    ProductsDao,
    ArtisansDao,
    FavoritesDao,
    SyncQueueDao,

    // =========================================================
    // LAB 17 — GPS HISTORY DAO
    // =========================================================

    LocationHistoryDao,
  ],
)

class AppDatabase extends _$AppDatabase {

  AppDatabase([
    QueryExecutor? executor,
  ]) : super(
          executor ?? _openConnection(),
        );

  // =============================================================
  // VERSION BD
  // =============================================================

  @override
  int get schemaVersion => 4;

  // =============================================================
  // MIGRATIONS
  // =============================================================

  @override
  MigrationStrategy get migration => MigrationStrategy(

        // =======================================================
        // CREATE
        // =======================================================

        onCreate: (Migrator m) async {

          await m.createAll();

          // =====================================================
          // ÍNDICES
          // =====================================================

          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_products_category ON products(category)',
          );

          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_products_artisan ON products(artisan)',
          );

          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_sync_queue_status ON sync_queue(status)',
          );

          // =====================================================
          // PRAGMA
          // =====================================================

          await customStatement(
            'PRAGMA journal_mode=WAL',
          );

          await customStatement(
            'PRAGMA foreign_keys=ON',
          );
        },

        // =======================================================
        // UPGRADE
        // =======================================================

        onUpgrade: (
          Migrator m,
          int from,
          int to,
        ) async {

          // =====================================================
          // LAB 16
          // =====================================================

          if (from < 3) {

            await customStatement(
              'ALTER TABLE products ADD COLUMN rating REAL DEFAULT 0.0',
            );
          }

          // =====================================================
          // LAB 17 — LOCATION HISTORY
          // =====================================================

          if (from < 4) {

            await m.createTable(
              locationHistoryTable,
            );
          }
        },

        // =======================================================
        // BEFORE OPEN
        // =======================================================

        beforeOpen: (details) async {

          await customStatement(
            'PRAGMA foreign_keys=ON',
          );
        },
      );

  // =============================================================
  // TESTING
  // =============================================================

  AppDatabase.forTesting(
    super.executor,
  );

  // =============================================================
  // CONNECTION
  // =============================================================

  static QueryExecutor _openConnection() {

    return driftDatabase(
      name: 'artesanias_andinas',
    );
  }
}