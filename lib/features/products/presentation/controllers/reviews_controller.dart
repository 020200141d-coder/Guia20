// lib/features/products/presentation/controllers/reviews_controller.dart
// Actividad de extensión — StreamProvider.family para reviews en tiempo real
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/reviews_datasource.dart';
import '../../data/models/product_review_model.dart';

final reviewsDataSourceProvider = Provider<ReviewsDataSource>(
  (ref) => ReviewsDataSource(),
);

// StreamProvider.family — emite automáticamente cuando alguien agrega una reseña
final reviewsProvider =
    StreamProvider.family<List<ProductReviewModel>, String>(
  (ref, productId) {
    final dataSource = ref.watch(reviewsDataSourceProvider);
    return dataSource.watchReviews(productId);
  },
);
