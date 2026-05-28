import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/app_tables.dart';

part 'products_dao.g.dart';

@DriftAccessor(tables: [Products])
class ProductsDao extends DatabaseAccessor<AppDatabase>
    with _$ProductsDaoMixin {
  ProductsDao(super.db);

  // ── READ ─────────────────────────────────────────────
  Future<List<Product>> getAllProducts() =>
      select(products).get();

  Stream<List<Product>> watchAllProducts() =>
      select(products).watch();

  Future<List<Product>> getByCategory(String category) =>
      (select(products)..where((p) => p.category.equals(category))).get();

  Future<List<Product>> search(String query) {
    final q = '%$query%';
    return (select(products)..where((p) =>
        p.name.like(q) |
        p.artisan.like(q) |
        p.origin.like(q))).get();
  }

  // ── CREATE / UPDATE ──────────────────────────────────
  Future<int> upsertProduct(ProductsCompanion p) =>
      into(products).insertOnConflictUpdate(p);

  Future<void> upsertProducts(List<ProductsCompanion> items) =>
      batch((b) => b.insertAllOnConflictUpdate(products, items));

  Future<int> updateStock(int productId, int newStock) =>
      (update(products)..where((p) => p.id.equals(productId)))
          .write(ProductsCompanion(stock: Value(newStock)));

  // 🔥 MÉTODO QUE TE PIDE LA GUÍA
  Future<bool> updateRatingAndCount(
    int productId,
    double rating,
    int count,
  ) async {
    final rows = await (update(products)
          ..where((p) => p.id.equals(productId)))
        .write(
      ProductsCompanion(
        rating: Value(rating.toInt()),
        reviewCount: Value(count),
      ),
    );

    return rows > 0;
  }

  // ── DELETE ───────────────────────────────────────────
  Future<int> deleteProduct(int id) =>
      (delete(products)..where((p) => p.id.equals(id))).go();

  Future<int> clearCache() => delete(products).go();
}