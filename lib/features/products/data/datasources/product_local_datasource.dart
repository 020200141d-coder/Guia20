// ============================================================================
//  features/products/data/datasources/product_local_datasource.dart
//
//  FUENTE DE DATOS LOCAL — Capa Data
//  Caché de productos en SQLite para modo Offline-First.
//
//  ✅ LAB 13: Migrado completamente a Drift DAOs.
//  watchProducts() expone el Stream reactivo de ProductsDao.
// ============================================================================

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/products_dao.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/product_model.dart';
import '../../domain/entities/product_entity.dart';

abstract class ProductLocalDataSource {
  Future<List<ProductModel>> getCachedProducts();
  Future<ProductModel> getCachedProductById(int id);
  Future<void> cacheProducts(List<ProductModel> products);

  /// ⭐ LAB 13: Stream reactivo — emite cada vez que la BD cambia
  Stream<List<ProductEntity>> watchProducts();
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  final ProductsDao _dao;

  const ProductLocalDataSourceImpl(this._dao);

  // ── READ ──────────────────────────────────────────────────────────────────

  @override
  Future<List<ProductModel>> getCachedProducts() async {
    try {
      final rows = await _dao.getAllProducts();
      return rows.map(_rowToModel).toList();
    } catch (e) {
      throw CacheException(message: 'Error al leer caché: $e');
    }
  }

  @override
  Future<ProductModel> getCachedProductById(int id) async {
    try {
      final rows = await _dao.getAllProducts();
      final row = rows.where((r) => r.id == id).firstOrNull;
      if (row == null) {
        throw CacheException(message: 'Producto #$id no encontrado en caché');
      }
      return _rowToModel(row);
    } catch (e) {
      throw CacheException(message: e.toString());
    }
  }

  // ── WRITE ─────────────────────────────────────────────────────────────────

  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    try {
      final companions = products.map((m) => ProductsCompanion.insert(
            name: m.name,
            description: Value(m.description),
            price: m.price,
            category: m.category,
            imageUrl: Value(m.imageUrl),
            stock: Value(m.stock),
            artisan: m.artisan,
            origin: m.origin,
            cachedAt: DateTime.now().millisecondsSinceEpoch,
          )).toList();
      await _dao.upsertProducts(companions);
    } catch (e) {
      throw DatabaseException(message: 'Error al guardar caché: $e');
    }
  }

  // ── STREAM (LAB 13) ───────────────────────────────────────────────────────

  /// ⭐ Expone el Stream de Drift: emite automáticamente cuando la BD cambia.
  /// ProductsDao.watchAllProducts() → select(products).watch()
  @override
  Stream<List<ProductEntity>> watchProducts() {
    return _dao.watchAllProducts().map(
          (rows) => rows.map((r) => _rowToModel(r).toEntity()).toList(),
        );
  }

  // ── HELPERS ───────────────────────────────────────────────────────────────

  ProductModel _rowToModel(Product row) {
    return ProductModel(
      id: row.id,
      name: row.name,
      description: row.description,
      price: row.price,
      category: row.category,
      imageUrl: row.imageUrl,
      stock: row.stock,
      artisan: row.artisan,
      origin: row.origin,
    );
  }
}