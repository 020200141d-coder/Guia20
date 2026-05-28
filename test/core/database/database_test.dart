import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:artesanias_andinas/core/database/app_database.dart';

AppDatabase createDb() {
  return AppDatabase.forTesting(NativeDatabase.memory());
}

void main() {
  // ───────────────── PRODUCTS ─────────────────
  group('ProductsDao — CRUD', () {

    test('INSERT', () async {
      final db = createDb();

      await db.productsDao.upsertProduct(
        ProductsCompanion.insert(
          name: 'Poncho',
          category: 'Textil',
          artisan: 'Juan',
          origin: 'Cusco',
          price: 50,
          stock: const Value(10),
          cachedAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );

      final result = await db.productsDao.getAllProducts();
      expect(result.length, 1);

      await db.close();
    });

    test('DELETE', () async {
      final db = createDb();

      await db.productsDao.upsertProduct(
        ProductsCompanion.insert(
          name: 'Test',
          category: 'Textil',
          artisan: 'Juan',
          origin: 'Cusco',
          price: 10,
          stock: const Value(1),
          cachedAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );

      final list = await db.productsDao.getAllProducts();
      await db.productsDao.deleteProduct(list.first.id);

      final result = await db.productsDao.getAllProducts();
      expect(result.isEmpty, true);

      await db.close();
    });

    // 🔥 TAREA 3: TEST DEL MÉTODO updateRatingAndCount
    test('UPDATE RATING AND COUNT', () async {
      final db = createDb();

      // 1. Insertar producto
      await db.productsDao.upsertProduct(
        ProductsCompanion.insert(
          name: 'Poncho',
          category: 'Textil',
          artisan: 'Juan',
          origin: 'Cusco',
          price: 50,
          stock: const Value(10),
          cachedAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );

      final list = await db.productsDao.getAllProducts();
      final product = list.first;

      // 2. Ejecutar actualización
      final result = await db.productsDao.updateRatingAndCount(
        product.id,
        4.5,
        20,
      );

      // 3. Verificar resultado
      expect(result, true);

      final updated = await db.productsDao.getAllProducts();

      expect(updated.first.rating, 4);        // double → int
      expect(updated.first.reviewCount, 20);

      await db.close();
    });
  });

  // ───────────────── FAVORITES ─────────────────
  group('FavoritesDao', () {
    test('INSERT', () async {
      final db = createDb();

      await db.favoritesDao.addFavorite(
        productId: 1,
        productName: 'Poncho',
      );

      final result = await db.favoritesDao.getAllFavorites();
      expect(result.length, 1);

      await db.close();
    });

    test('MULTIPLES FAVORITOS', () async {
      final db = createDb();

      await db.favoritesDao.addFavorite(
        productId: 1,
        productName: 'Poncho',
      );

      await db.favoritesDao.addFavorite(
        productId: 2,
        productName: 'Chullo',
      );

      final result = await db.favoritesDao.getAllFavorites();
      expect(result.length, 2);

      await db.close();
    });
  });

  // ───────────────── ARTISANS ─────────────────
  group('ArtisansDao', () {
    test('INSERT', () async {
      final db = createDb();

      await db.artisansDao.upsertArtisan(
        ArtisansCompanion.insert(
          name: 'Pedro',
          community: 'Cusco',
          specialty: 'Textiles',
          cachedAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );

      final result = await db.artisansDao.getAllArtisans();
      expect(result.length, 1);

      await db.close();
    });
  });
}