// ============================================================================
//  features/products/presentation/controllers/product_controller.dart
//
//  LAB 13 — Riverpod UI ↔ Dominio
//  ─────────────────────────────────────────────────────────────────────────
//  CAMBIOS LAB 13:
//  ✅ ProductListController.build() suscribe al STREAM de Drift (watchProducts)
//     → la UI se actualiza automáticamente cuando la BD local cambia.
//  ✅ selectedCategoryProvider + filteredProductsProvider (provider derivado)
//  ✅ showOnlyPremiumProvider + filteredCountProvider (actividad de extensión)
//  ✅ isFavoriteProvider con ref.select() para rebuilds mínimos
//  ✅ updateProductStock() con persistencia real en ProductsDao
// ============================================================================

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/usecases/get_products_usecase.dart';
import '../../domain/usecases/get_product_detail_usecase.dart';
import '../../domain/usecases/search_products_usecase.dart';
import '../../data/datasources/product_local_datasource.dart';
import '../../../../core/database/app_database.dart';

// ─────────────────────────────────────────────────────────────────────────────
// PROVIDERS DE FILTRO
// ─────────────────────────────────────────────────────────────────────────────

/// Categoría seleccionada en el filtro (null = todas)
final selectedCategoryProvider = StateProvider<ProductCategory?>((ref) => null);

/// ⭐ ACTIVIDAD DE EXTENSIÓN — Filtro premium
final showOnlyPremiumProvider = StateProvider<bool>((ref) => false);

// ─────────────────────────────────────────────────────────────────────────────
// PRODUCT LIST CONTROLLER — Stream reactivo de Drift (LAB 13)
// ─────────────────────────────────────────────────────────────────────────────

final productListProvider =
    AsyncNotifierProvider<ProductListController, List<ProductEntity>>(
  ProductListController.new,
);

class ProductListController extends AsyncNotifier<List<ProductEntity>> {
  late final GetProductsUseCase _getProducts;
  late final ProductLocalDataSource _localDataSource;

  /// Todos los productos sin filtrar (fuente de verdad)
  List<ProductEntity> _allProducts = [];

  @override
  Future<List<ProductEntity>> build() async {
    _getProducts = sl<GetProductsUseCase>();
    _localDataSource = sl<ProductLocalDataSource>();

    // ⭐ LAB 13: Suscribirse al STREAM de Drift
    // watchProducts() → ProductsDao.watchAllProducts() → select(products).watch()
    // Emite automáticamente cada vez que la BD local cambia.
    final subscription = _localDataSource.watchProducts().listen((products) {
      _allProducts = products;
      state = AsyncValue.data(products);
    });

    // Limpieza al destruirse el provider
    ref.onDispose(subscription.cancel);

    // Carga inicial: API → Drift → Stream emite → state = AsyncData
    return _fetchAndCache();
  }

  /// Obtiene productos de la API y los guarda en Drift.
  /// El Stream de Drift emitirá automáticamente tras el upsert.
  Future<List<ProductEntity>> _fetchAndCache() async {
    final result = await _getProducts(NoParams());
    return result.fold(
      (failure) {
        // Si falla la API, el Stream ya tiene los datos del caché
        if (_allProducts.isNotEmpty) return _allProducts;
        throw Exception(failure.message);
      },
      (products) {
        _allProducts = products;
        return products;
      },
    );
  }

  /// Pull-to-refresh: recarga desde la API
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      _allProducts = await _fetchAndCache();
      state = AsyncValue.data(_allProducts);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// ⭐ LAB 13: Actualiza el stock de un producto con persistencia real en Drift
  Future<void> updateProductStock(int productId, int newStock) async {
    final db = sl<AppDatabase>();
    await db.productsDao.updateStock(productId, newStock);
    // El Stream de Drift emitirá automáticamente → UI se actualiza sola
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PROVIDERS DERIVADOS (LAB 13)
// ─────────────────────────────────────────────────────────────────────────────

/// ⭐ filteredProductsProvider — combina categoría + premium
/// Se recalcula reactivamente cuando cambia cualquiera de sus dependencias.
final filteredProductsProvider = Provider<List<ProductEntity>>((ref) {
  final productsAsync = ref.watch(productListProvider);
  final selectedCategory = ref.watch(selectedCategoryProvider);
  final showPremium = ref.watch(showOnlyPremiumProvider);

  final all = productsAsync.valueOrNull ?? [];

  return all.where((p) {
    final categoryMatch =
        selectedCategory == null || p.category == selectedCategory;
    final premiumMatch = !showPremium || p.isPremium;
    return categoryMatch && premiumMatch;
  }).toList();
});

/// ⭐ ACTIVIDAD DE EXTENSIÓN — Conteo de productos filtrados en tiempo real
final filteredCountProvider = Provider<int>((ref) {
  return ref.watch(filteredProductsProvider).length;
});

// ─────────────────────────────────────────────────────────────────────────────
// SEARCH CONTROLLER
// ─────────────────────────────────────────────────────────────────────────────

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider =
    AsyncNotifierProvider<SearchController, List<ProductEntity>>(
  SearchController.new,
);

class SearchController extends AsyncNotifier<List<ProductEntity>> {
  late final SearchProductsUseCase _searchProducts;

  @override
  Future<List<ProductEntity>> build() async {
    _searchProducts = sl<SearchProductsUseCase>();
    return [];
  }

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      state = const AsyncValue.data([]);
      return;
    }
    state = const AsyncValue.loading();
    final result = await _searchProducts(SearchProductsParams(query: query));
    state = result.fold(
      (failure) => AsyncValue.error(failure.message, StackTrace.current),
      (products) => AsyncValue.data(products),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PRODUCT DETAIL CONTROLLER
// ─────────────────────────────────────────────────────────────────────────────

final productDetailProvider = AsyncNotifierProviderFamily<
    ProductDetailController, ProductEntity, int>(
  ProductDetailController.new,
);

class ProductDetailController
    extends FamilyAsyncNotifier<ProductEntity, int> {
  late final GetProductDetailUseCase _getDetail;

  @override
  Future<ProductEntity> build(int id) async {
    _getDetail = sl<GetProductDetailUseCase>();
    final result = await _getDetail(GetProductDetailParams(id: id));
    return result.fold(
      (failure) => throw Exception(failure.message),
      (product) => product,
    );
  }
}
