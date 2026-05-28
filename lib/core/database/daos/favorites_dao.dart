import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/app_tables.dart';

part 'favorites_dao.g.dart';

@DriftAccessor(tables: [Favorites, SyncQueue])
class FavoritesDao extends DatabaseAccessor<AppDatabase>
    with _$FavoritesDaoMixin {
  FavoritesDao(super.db);

  // ─────────────────────────────────────────────
  // READ
  // ─────────────────────────────────────────────

  Future<List<Favorite>> getAllFavorites() {
    return select(favorites).get();
  }

  Stream<List<Favorite>> watchAllFavorites() {
    return select(favorites).watch();
  }

  Future<Favorite?> getByProductId(int productId) {
    return (select(favorites)
          ..where((f) => f.productId.equals(productId)))
        .getSingleOrNull();
  }

  // ─────────────────────────────────────────────
  // CREATE (OFFLINE-FIRST)
  // ─────────────────────────────────────────────

  Future<int> addFavorite({
    required int productId,
    required String productName,
  }) async {
    final id = await into(favorites).insert(
      FavoritesCompanion.insert(
        productId: productId,
        productName: productName,
        addedAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );

    // Sync queue (offline-first)
    await into(syncQueue).insert(
      SyncQueueCompanion.insert(
        operation: 'INSERT',
        entityType: 'favorite',
        entityId: productId,
        payload: const Value(null),
        createdAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );

    return id;
  }

  // ─────────────────────────────────────────────
  // DELETE
  // ─────────────────────────────────────────────

  Future<int> removeFavorite(int productId) async {
    final result = await (delete(favorites)
          ..where((f) => f.productId.equals(productId)))
        .go();

    await into(syncQueue).insert(
      SyncQueueCompanion.insert(
        operation: 'DELETE',
        entityType: 'favorite',
        entityId: productId,
        payload: const Value(null),
        createdAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );

    return result;
  }

  // ─────────────────────────────────────────────
  // CLEAR
  // ─────────────────────────────────────────────

  Future<int> clearFavorites() {
    return delete(favorites).go();
  }
}