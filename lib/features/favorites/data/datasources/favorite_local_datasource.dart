import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/favorite_model.dart';

abstract class FavoriteLocalDataSource {
  Future<List<FavoriteModel>> getFavorites();
  Future<void> addFavorite(int productId, String productName);
  Future<void> removeFavorite(int productId);
  Future<bool> isFavorite(int productId);
}

class FavoriteLocalDataSourceImpl implements FavoriteLocalDataSource {
  final AppDatabase database;

  const FavoriteLocalDataSourceImpl({required this.database});

  @override
  Future<List<FavoriteModel>> getFavorites() async {
    try {
      final rows = await database.select(database.favorites).get();

      return rows.map((e) {
        return FavoriteModel(
          id: e.id,
          productId: e.productId,
          productName: e.productName,
          addedAt: e.addedAt,
        );
      }).toList();
    } catch (e) {
      throw DatabaseException(
        message: 'Error al obtener favoritos: $e',
      );
    }
  }

  @override
  Future<void> addFavorite(int productId, String productName) async {
    try {
      await database.into(database.favorites).insert(
            FavoritesCompanion.insert(
              productId: productId,
              productName: productName,
              addedAt: DateTime.now().millisecondsSinceEpoch,
            ),
          );

      await database.into(database.syncQueue).insert(
            SyncQueueCompanion.insert(
              operation: 'INSERT',
              entityType: 'favorite',
              entityId: productId,
              payload: Value(null),
              createdAt: DateTime.now().millisecondsSinceEpoch,
            ),
          );
    } catch (e) {
      throw DatabaseException(
        message: 'Error al agregar favorito: $e',
      );
    }
  }

  @override
  Future<void> removeFavorite(int productId) async {
    try {
      await (database.delete(database.favorites)
            ..where((tbl) => tbl.productId.equals(productId)))
          .go();

      await database.into(database.syncQueue).insert(
            SyncQueueCompanion.insert(
              operation: 'DELETE',
              entityType: 'favorite',
              entityId: productId,
              payload: Value(null),
              createdAt: DateTime.now().millisecondsSinceEpoch,
            ),
          );
    } catch (e) {
      throw DatabaseException(
        message: 'Error al eliminar favorito: $e',
      );
    }
  }

  @override
  Future<bool> isFavorite(int productId) async {
    try {
      final result = await (database.select(database.favorites)
            ..where((tbl) => tbl.productId.equals(productId)))
          .getSingleOrNull();

      return result != null;
    } catch (e) {
      throw DatabaseException(
        message: 'Error al verificar favorito: $e',
      );
    }
  }
}