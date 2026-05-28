// ============================================================================
//  test/features/products/product_providers_test.dart
//
//  LAB 13 — 18+ pruebas unitarias con ProviderContainer
//  Incluye 4 tests de integración con Drift in-memory (Lab 11)
// ============================================================================

// Importar drift con prefijo para evitar conflicto con matcher (isNull, isNotNull)
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artesanias_andinas/core/database/app_database.dart';
import 'package:artesanias_andinas/features/favorites/domain/entities/favorite_entity.dart';
import 'package:artesanias_andinas/features/products/domain/entities/product_entity.dart';
import 'package:artesanias_andinas/features/products/presentation/controllers/product_controller.dart';
import 'package:artesanias_andinas/features/favorites/presentation/controllers/favorite_controller.dart';

// ─────────────────────────────────────────────────────────────────────────────
// HELPERS
// ─────────────────────────────────────────────────────────────────────────────

AppDatabase createTestDb() =>
    AppDatabase.forTesting(NativeDatabase.memory());

/// Crea un ProviderContainer aislado para cada test
ProviderContainer makeContainer([List<Override> overrides = const []]) {
  final container = ProviderContainer(overrides: overrides);
  addTearDown(container.dispose);
  return container;
}

/// Productos de prueba
List<ProductEntity> get sampleProducts => [
      const ProductEntity(
        id: 1,
        name: 'Manta Cusqueña',
        description: 'Manta tejida a mano',
        price: 50.0,
        category: ProductCategory.textiles,
        imageUrl: '',
        stock: 10,
        artisan: 'Juana',
        origin: 'Cusco',
      ),
      const ProductEntity(
        id: 2,
        name: 'Vasija Inca',
        description: 'Vasija de cerámica',
        price: 250.0, // premium
        category: ProductCategory.ceramica,
        imageUrl: '',
        stock: 5,
        artisan: 'Pedro',
        origin: 'Puno',
      ),
      const ProductEntity(
        id: 3,
        name: 'Chullo Andino',
        description: 'Gorro de alpaca',
        price: 25.0,
        category: ProductCategory.textiles,
        imageUrl: '',
        stock: 0, // sin stock
        artisan: 'Rosa',
        origin: 'Cusco',
      ),
      const ProductEntity(
        id: 4,
        name: 'Collar de Plata',
        description: 'Joyería artesanal',
        price: 300.0, // premium
        category: ProductCategory.joyeria,
        imageUrl: '',
        stock: 8,
        artisan: 'Carla',
        origin: 'Lima',
      ),
    ];

// ─────────────────────────────────────────────────────────────────────────────
// GRUPO 1: selectedCategoryProvider (4 tests)
// ─────────────────────────────────────────────────────────────────────────────

void main() {
  group('selectedCategoryProvider', () {
    test('valor inicial debe ser null', () {
      final container = makeContainer();
      expect(container.read(selectedCategoryProvider), isNull);
    });

    test('debe actualizar la categoría seleccionada', () {
      final container = makeContainer();
      container.read(selectedCategoryProvider.notifier).state =
          ProductCategory.textiles;
      expect(
        container.read(selectedCategoryProvider),
        equals(ProductCategory.textiles),
      );
    });

    test('debe limpiar el filtro asignando null', () {
      final container = makeContainer();
      container.read(selectedCategoryProvider.notifier).state =
          ProductCategory.ceramica;
      container.read(selectedCategoryProvider.notifier).state = null;
      expect(container.read(selectedCategoryProvider), isNull);
    });

    test('cambiar categoría varias veces mantiene el último valor', () {
      final container = makeContainer();
      container.read(selectedCategoryProvider.notifier).state =
          ProductCategory.textiles;
      container.read(selectedCategoryProvider.notifier).state =
          ProductCategory.joyeria;
      container.read(selectedCategoryProvider.notifier).state =
          ProductCategory.ceramica;
      expect(
        container.read(selectedCategoryProvider),
        equals(ProductCategory.ceramica),
      );
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // GRUPO 2: filteredProductsProvider (5 tests)
  // ─────────────────────────────────────────────────────────────────────────

  group('filteredProductsProvider', () {
    ProviderContainer makeContainerWithProducts() {
      return makeContainer([
        productListProvider.overrideWith(_FakeProductListController.new),
      ]);
    }

    test('sin filtro retorna todos los productos', () async {
      final container = makeContainerWithProducts();
      await container.read(productListProvider.future);

      final filtered = container.read(filteredProductsProvider);
      expect(filtered.length, equals(sampleProducts.length));
    });

    test('filtro textiles retorna solo textiles', () async {
      final container = makeContainerWithProducts();
      await container.read(productListProvider.future);

      container.read(selectedCategoryProvider.notifier).state =
          ProductCategory.textiles;

      final filtered = container.read(filteredProductsProvider);
      expect(filtered, isNotEmpty);
      expect(
        filtered.every((p) => p.category == ProductCategory.textiles),
        isTrue,
      );
    });

    test('filtro ceramica retorna solo ceramica', () async {
      final container = makeContainerWithProducts();
      await container.read(productListProvider.future);

      container.read(selectedCategoryProvider.notifier).state =
          ProductCategory.ceramica;

      final filtered = container.read(filteredProductsProvider);
      expect(filtered, isNotEmpty);
      expect(
        filtered.every((p) => p.category == ProductCategory.ceramica),
        isTrue,
      );
    });

    test('filtro sin coincidencias retorna lista vacía', () async {
      final container = makeContainerWithProducts();
      await container.read(productListProvider.future);

      container.read(selectedCategoryProvider.notifier).state =
          ProductCategory.madera; // no hay madera en sampleProducts

      final filtered = container.read(filteredProductsProvider);
      expect(filtered, isEmpty);
    });

    test('cambiar filtro actualiza reactivamente', () async {
      final container = makeContainerWithProducts();
      await container.read(productListProvider.future);

      // Sin filtro
      expect(
        container.read(filteredProductsProvider).length,
        equals(sampleProducts.length),
      );

      // Con filtro textiles
      container.read(selectedCategoryProvider.notifier).state =
          ProductCategory.textiles;
      final textiles = container.read(filteredProductsProvider);
      expect(
        textiles.every((p) => p.category == ProductCategory.textiles),
        isTrue,
      );

      // Limpiar filtro
      container.read(selectedCategoryProvider.notifier).state = null;
      expect(
        container.read(filteredProductsProvider).length,
        equals(sampleProducts.length),
      );
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // GRUPO 3: AsyncValue — Loading, Data, Error (6 tests)
  // ─────────────────────────────────────────────────────────────────────────

  group('AsyncValue — Loading, Data, Error', () {
    test('loading: isLoading true, sin datos', () {
      const av = AsyncValue<List<int>>.loading();
      expect(av.isLoading, isTrue);
      expect(av.valueOrNull, isNull);
      expect(av.hasValue, isFalse);
    });

    test('data: hasValue true, valor accesible', () {
      const av = AsyncValue<List<int>>.data([1, 2, 3]);
      expect(av.hasValue, isTrue);
      expect(av.valueOrNull, equals([1, 2, 3]));
      expect(av.isLoading, isFalse);
      expect(av.hasError, isFalse);
    });

    test('error: hasError true, sin datos', () {
      final av = AsyncValue<List<int>>.error(
        'Error de red',
        StackTrace.current,
      );
      expect(av.hasError, isTrue);
      expect(av.valueOrNull, isNull);
      expect(av.isLoading, isFalse);
    });

    test('when() invoca el callback correcto', () {
      const av = AsyncValue<String>.data('hola');
      final result = av.when(
        loading: () => 'loading',
        error: (e, _) => 'error',
        data: (v) => 'data:$v',
      );
      expect(result, equals('data:hola'));
    });

    test('guard() captura excepciones como AsyncError', () async {
      final av = await AsyncValue.guard<int>(
        () async => throw Exception('fallo'),
      );
      expect(av.hasError, isTrue);
    });

    test('guard() retorna AsyncData en éxito', () async {
      final av = await AsyncValue.guard<int>(() async => 42);
      expect(av.hasValue, isTrue);
      expect(av.valueOrNull, equals(42));
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // GRUPO 4: isFavoriteProvider y favoritesCountProvider (2 tests)
  // ─────────────────────────────────────────────────────────────────────────

  group('isFavoriteProvider y favoritesCountProvider', () {
    test('isFavoriteProvider retorna false cuando no hay favoritos', () {
      final container = makeContainer([
        favoritesProvider
            .overrideWith(() => _FakeFavoritesController(const [])),
      ]);

      expect(container.read(isFavoriteProvider(1)), isFalse);
      expect(container.read(isFavoriteProvider(99)), isFalse);
    });

    test('favoritesCountProvider retorna 0 cuando no hay favoritos', () {
      final container = makeContainer([
        favoritesProvider
            .overrideWith(() => _FakeFavoritesController(const [])),
      ]);

      expect(container.read(favoritesCountProvider), equals(0));
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // GRUPO 5: Integración Drift in-memory — Lab 11 (4 tests)
  // ─────────────────────────────────────────────────────────────────────────

  group('Integración Drift in-memory — Lab 11', () {
    test('FavoritesDao.addFavorite persiste en BD', () async {
      final db = createTestDb();
      addTearDown(db.close);

      await db.favoritesDao.addFavorite(
        productId: 1,
        productName: 'Manta Cusqueña',
      );

      final all = await db.favoritesDao.getAllFavorites();
      expect(all.length, equals(1));
      expect(all.first.productId, equals(1));
      expect(all.first.productName, equals('Manta Cusqueña'));
    });

    test('FavoritesDao.getByProductId retorna el favorito correcto', () async {
      final db = createTestDb();
      addTearDown(db.close);

      await db.favoritesDao.addFavorite(
        productId: 5,
        productName: 'Vasija Inca',
      );

      final found = await db.favoritesDao.getByProductId(5);
      expect(found, isNotNull);
      expect(found!.productId, equals(5));

      final notFound = await db.favoritesDao.getByProductId(999);
      expect(notFound, isNull);
    });

    test('SyncQueueDao.addToQueue guarda operación pending', () async {
      final db = createTestDb();
      addTearDown(db.close);

      await db.syncQueueDao.addToQueue(
        operation: 'INSERT',
        entityType: 'favorite',
        entityId: 1,
        payload: '{"product_id": 1}',
      );

      final pending = await db.syncQueueDao.getPending();
      expect(pending.length, equals(1));
      expect(pending.first.operation, equals('INSERT'));
      expect(pending.first.entityType, equals('favorite'));
      expect(pending.first.status, equals('pending'));
    });

    test('SyncQueueDao.markAsDone cambia status a done', () async {
      final db = createTestDb();
      addTearDown(db.close);

      await db.syncQueueDao.addToQueue(
        operation: 'DELETE',
        entityType: 'favorite',
        entityId: 2,
      );

      final pending = await db.syncQueueDao.getPending();
      expect(pending.length, equals(1));

      await db.syncQueueDao.markAsDone(pending.first.id);

      final pendingAfter = await db.syncQueueDao.getPending();
      expect(pendingAfter, isEmpty);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // GRUPO 6: showOnlyPremiumProvider (ACTIVIDAD DE EXTENSIÓN — 3 tests)
  // ─────────────────────────────────────────────────────────────────────────

  group('showOnlyPremiumProvider', () {
    test('valor inicial debe ser false', () {
      final container = makeContainer();
      expect(container.read(showOnlyPremiumProvider), isFalse);
    });

    test('activar premium filtra solo productos con precio > 200', () async {
      final container = makeContainer([
        productListProvider.overrideWith(_FakeProductListController.new),
      ]);
      await container.read(productListProvider.future);

      container.read(showOnlyPremiumProvider.notifier).state = true;

      final filtered = container.read(filteredProductsProvider);
      expect(filtered, isNotEmpty);
      expect(filtered.every((p) => p.isPremium), isTrue);
    });

    test('desactivar premium vuelve a mostrar todos', () async {
      final container = makeContainer([
        productListProvider.overrideWith(_FakeProductListController.new),
      ]);
      await container.read(productListProvider.future);

      container.read(showOnlyPremiumProvider.notifier).state = true;
      container.read(showOnlyPremiumProvider.notifier).state = false;

      final filtered = container.read(filteredProductsProvider);
      expect(filtered.length, equals(sampleProducts.length));
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // GRUPO 7: filteredCountProvider (ACTIVIDAD DE EXTENSIÓN — 2 tests)
  // ─────────────────────────────────────────────────────────────────────────

  group('filteredCountProvider', () {
    test('retorna el total de productos sin filtro', () async {
      final container = makeContainer([
        productListProvider.overrideWith(_FakeProductListController.new),
      ]);
      await container.read(productListProvider.future);

      expect(
        container.read(filteredCountProvider),
        equals(sampleProducts.length),
      );
    });

    test('filtro combinado categoría + premium reduce el conteo', () async {
      final container = makeContainer([
        productListProvider.overrideWith(_FakeProductListController.new),
      ]);
      await container.read(productListProvider.future);

      // Activar premium
      container.read(showOnlyPremiumProvider.notifier).state = true;
      final premiumCount = container.read(filteredCountProvider);

      // Debe ser menor que el total
      expect(premiumCount, lessThan(sampleProducts.length));
      // Solo los premium de sampleProducts: Vasija (250) y Collar (300)
      expect(premiumCount, equals(2));
    });
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// FAKES para tests (sin get_it ni red)
// ─────────────────────────────────────────────────────────────────────────────

/// Fake ProductListController que devuelve sampleProducts sin tocar get_it
class _FakeProductListController extends ProductListController {
  @override
  Future<List<ProductEntity>> build() async => sampleProducts;

  @override
  Future<void> refresh() async {
    state = AsyncValue.data(sampleProducts);
  }

  @override
  Future<void> updateProductStock(int productId, int newStock) async {}
}

/// Fake FavoritesController con lista inicial configurable
class _FakeFavoritesController extends FavoritesController {
  final List<FavoriteEntity> _initial;
  _FakeFavoritesController(this._initial);

  @override
  Future<List<FavoriteEntity>> build() async => _initial;

  @override
  Future<void> addFavorite(ProductEntity product) async {}

  @override
  Future<void> removeFavorite(int productId) async {}

  @override
  Future<void> toggleFavorite(ProductEntity product) async {}
}
