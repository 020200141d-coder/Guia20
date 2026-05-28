// lib/features/products/data/models/product_review_model.dart
// Actividad de extensión — Reviews en tiempo real
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductReviewModel {
  final String reviewId;   // == uid del autor (una reseña por usuario)
  final int rating;        // 1-5
  final String comment;
  final String authorId;
  final String authorName;
  final DateTime? createdAt;

  const ProductReviewModel({
    required this.reviewId,
    required this.rating,
    required this.comment,
    required this.authorId,
    required this.authorName,
    this.createdAt,
  });

  factory ProductReviewModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProductReviewModel(
      reviewId: doc.id,
      rating: (data['rating'] as num?)?.toInt() ?? 1,
      comment: data['comment'] as String? ?? '',
      authorId: data['authorId'] as String? ?? '',
      authorName: data['authorName'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'rating': rating,
        'comment': comment,
        'authorId': authorId,
        'authorName': authorName,
        'createdAt': FieldValue.serverTimestamp(),
      };

  bool get isValid => rating >= 1 && rating <= 5 && comment.isNotEmpty;
}
