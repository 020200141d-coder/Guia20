// lib/core/database/daos/artisans_dao.dart
import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/app_tables.dart';

part 'artisans_dao.g.dart'; // generado por build_runner

@DriftAccessor(tables: [Artisans])
class ArtisansDao extends DatabaseAccessor<AppDatabase>
with _$ArtisansDaoMixin {
ArtisansDao(super.db);

// ── READ ──────────────────────────────────────────────────────────
Future<List<Artisan>> getAllArtisans() =>
select(artisans).get();

// ⭐ Stream reactivo: la UI se actualiza automáticamente
Stream<List<Artisan>> watchAllArtisans() =>
select(artisans).watch();

Future<List<Artisan>> getByCommunity(String community) =>
(select(artisans)..where((a) => a.community.equals(community))).get();

// ── CREATE/UPDATE ─────────────────────────────────────────────────
Future<int> upsertArtisan(ArtisansCompanion a) =>
into(artisans).insertOnConflictUpdate(a);

// ⭐ Batch: MUCHO más rápido que insertar uno por uno
Future<void> upsertArtisans(List<ArtisansCompanion> items) =>
batch((b) => b.insertAllOnConflictUpdate(artisans, items));

// ── DELETE ────────────────────────────────────────────────────────
Future<int> deleteArtisan(int id) =>
(delete(artisans)..where((a) => a.id.equals(id))).go();

Future<int> clearCache() => delete(artisans).go();
}