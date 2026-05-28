// lib/features/products/data/models/product_firestore_model.dart — Lab 16
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import 'product_model.dart';

// Extensión de ProductModel — no modifica el archivo original del Lab 09
extension ProductModelFirestore on ProductModel {
  // Firestore DocumentSnapshot → ProductModel
  static ProductModel fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProductModel(
      id: int.tryParse(doc.id) ?? (data['id'] as num?)?.toInt() ?? 0,
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      category: data['category'] as String? ?? 'otro',
      imageUrl: data['imageUrl'] as String? ?? data['image'] as String? ?? '',
      stock: (data['stock'] as num?)?.toInt() ?? 0,
      artisan: data['artisan'] as String? ?? 'Artesano Andino',
      origin: data['origin'] as String? ?? 'Cusco',
    );
  }

  // ProductModel → Companion de Drift (para guardar en SQLite)
  ProductsCompanion toDriftCompanion() => ProductsCompanion.insert(
        id: Value(id),
        name: name,
        description: Value(description),
        price: price,
        category: category,
        imageUrl: Value(imageUrl),
        stock: Value(stock),
        artisan: artisan,
        origin: origin,
        cachedAt: DateTime.now().millisecondsSinceEpoch,
      );
}
