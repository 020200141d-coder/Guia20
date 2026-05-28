// ============================================================================
//  features/favorites/presentation/controllers/favorite_controller.dart
//
//  LAB 13 — FavoritesController con actualización optimista
//  ─────────────────────────────────────────────────────────────────────────
//  CAMBIOS LAB 13:
//  ✅ addFavorite/removeFavorite con actualización optimista + rollback
//  ✅ isFavoriteProvider con ref.select() → rebuilds mínimos por ProductCard
//  ✅ favoritesCountProvider → badge en AppBar
//  ✅ La sync_queue se encola automáticamente en FavoriteRepositoryImpl (Lab 12)
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/favorite_entity.dart';
import '../../domain/usecases/get_favorites_usecase.dart';
import '../../domain/usecases/add_favorite_usecase.dart';
import '../../../products/domain/entities/product_entity.dart';

// ─────────────────────────────────────────────────────────────────────────────
// FAVORITES CONTROLLER
// ─────────────────────────────────────────────────────────────────────────────

final favoritesProvider =
    AsyncNotifierProvider<FavoritesController, List<FavoriteEntity>>(
  FavoritesController.new,
);

class FavoritesController extends AsyncNotifier<List<FavoriteEntity>> {
  late final GetFavoritesUseCase _getFavorites;
  late final AddFavoriteUseCase _addFavorite;
  late final RemoveFavoriteUseCase _removeFavorite;

  @override
  Future<List<FavoriteEntity>> build() async {
    _getFavorites = sl<GetFavoritesUseCase>();
    _addFavorite = sl<AddFavoriteUseCase>();
    _removeFavorite = sl<RemoveFavoriteUseCase>();
    return _loadFromDrift();
  }

  Future<List<FavoriteEntity>> _loadFromDrift() async {
    final result = await _getFavorites(NoParams());
    return result.fold((_) => [], (list) => list);
  }

  /// ⭐ LAB 13: Actualización optimista con rollback automático
  Future<void> addFavorite(ProductEntity product) async {
    final previousState = state;

    // 1. OPTIMISTA: UI responde instantáneamente
    final optimisticList = <FavoriteEntity>[
      ...state.valueOrNull ?? [],
      FavoriteEntity(
        id: -1, // ID temporal hasta que Drift asigne el real
        productId: product.id,
        productName: product.name,
        addedAt: DateTime.now(),
      ),
    ];
    state = AsyncValue.data(optimisticList);

    // 2. PERSISTIR via FavoriteRepository (Lab 12)
    // FavoriteRepositoryImpl.addFavorite():
    //   → FavoriteLocalDataSourceImpl.addFavorite() → FavoritesDao (Drift, Lab 11)
    //   → SyncQueueDao.enqueue(operation: INSERT, entityType: favorite) ← Lab 12
    final result = await _addFavorite(
      AddFavoriteParams(
        productId: product.id,
        productName: product.name,
      ),
    );

    result.fold(
      (failure) {
        // ROLLBACK: revertir al estado anterior si falla
        state = previousState;
      },
      (_) async {
        // Recargar para obtener el ID real asignado por Drift
        state = AsyncValue.data(await _loadFromDrift());
      },
    );
  }

  /// ⭐ LAB 13: Eliminación optimista con rollback automático
  Future<void> removeFavorite(int productId) async {
    final previousState = state;

    // 1. OPTIMISTA: quitar de la lista inmediatamente
    final optimisticList = (state.valueOrNull ?? [])
        .where((f) => f.productId != productId)
        .toList();
    state = AsyncValue.data(optimisticList);

    // 2. PERSISTIR via FavoriteRepository (Lab 12)
    final result = await _removeFavorite(
      RemoveFavoriteParams(productId: productId),
    );

    result.fold(
      (failure) {
        // ROLLBACK si falla
        state = previousState;
      },
      (_) async {
        state = AsyncValue.data(await _loadFromDrift());
      },
    );
  }

  Future<void> toggleFavorite(ProductEntity product) async {
    final current = state.value ?? [];
    final exists = current.any((f) => f.productId == product.id);
    if (exists) {
      await removeFavorite(product.id);
    } else {
      await addFavorite(product);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PROVIDERS DERIVADOS (LAB 13)
// ─────────────────────────────────────────────────────────────────────────────

/// ⭐ isFavoriteProvider — Provider.family con ref.select()
/// Solo reconstruye el ProductCard del producto afectado, no todos.
final isFavoriteProvider = Provider.family<bool, int>((ref, productId) {
  return ref.watch(
    favoritesProvider.select(
      (asyncFavs) =>
          asyncFavs.valueOrNull?.any((f) => f.productId == productId) ?? false,
    ),
  );
});

/// ⭐ favoritesCountProvider — badge en AppBar
/// Solo reconstruye cuando cambia el número total de favoritos.
final favoritesCountProvider = Provider<int>((ref) {
  return ref.watch(
    favoritesProvider.select(
      (asyncFavs) => asyncFavs.valueOrNull?.length ?? 0,
    ),
  );
});
