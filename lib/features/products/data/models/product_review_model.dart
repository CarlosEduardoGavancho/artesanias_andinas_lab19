// ============================================================================
//  features/products/data/models/product_review_model.dart
//
//  Modelo de reseña de producto — Actividad de Extensión Lab 15/16.
//  Regla Firestore: reviewId == uid (una reseña por usuario).
//  Restricciones del negocio: rating 1-5, comment ≥ 10 caracteres.
// ============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class ProductReviewModel extends Equatable {
  final String authorId;
  final String authorName;
  final int rating;
  final String comment;
  final DateTime createdAt;

  const ProductReviewModel({
    required this.authorId,
    required this.authorName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  // ── Validaciones (espejadas en las Security Rules de Firestore) ──────────

  bool get isValidRating => rating >= 1 && rating <= 5;

  bool get hasValidComment => comment.trim().length >= 10;

  bool get isValid => isValidRating && hasValidComment;

  // ── Deserialización desde Firestore ──────────────────────────────────────

  factory ProductReviewModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ProductReviewModel.fromMap(data);
  }

  factory ProductReviewModel.fromMap(Map<String, dynamic> map) {
    return ProductReviewModel(
      authorId: map['authorId'] as String? ?? '',
      authorName: map['authorName'] as String? ?? '',
      rating: (map['rating'] as num?)?.toInt() ?? 1,
      comment: map['comment'] as String? ?? '',
      createdAt: _parseDateTime(map['createdAt']),
    );
  }

  // ── Serialización a Firestore ────────────────────────────────────────────

  Map<String, dynamic> toMap() => {
        'authorId': authorId,
        'authorName': authorName,
        'rating': rating,
        'comment': comment,
        'createdAt': FieldValue.serverTimestamp(),
      };

  // ── Helper ────────────────────────────────────────────────────────────────

  static DateTime _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return DateTime.now();
  }

  @override
  List<Object?> get props => [authorId, authorName, rating, comment, createdAt];
}
