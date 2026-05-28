// lib/features/products/data/datasources/reviews_datasource.dart
// Actividad de extensión — Reviews en tiempo real con Firestore Stream
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/product_review_model.dart';

class ReviewsDataSource {
  final FirebaseFirestore _firestore;

  ReviewsDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // Stream en tiempo real de reseñas de un producto
  Stream<List<ProductReviewModel>> watchReviews(String productId) {
    return _firestore
        .collection('products')
        .doc(productId)
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map(ProductReviewModel.fromFirestore).toList());
  }

  // Agregar reseña — reviewId == uid (una por usuario)
  Future<void> addReview(String productId, ProductReviewModel review) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw Exception('Usuario no autenticado');
    if (!review.isValid) throw Exception('Rating debe ser entre 1 y 5');

    await _firestore
        .collection('products')
        .doc(productId)
        .collection('reviews')
        .doc(uid)
        .set(review.toFirestore());
  }
}
