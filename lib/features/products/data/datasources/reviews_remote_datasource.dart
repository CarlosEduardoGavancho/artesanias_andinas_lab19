// ============================================================================
//  features/products/data/datasources/reviews_remote_datasource.dart
//
//  DataSource de reseñas en Firestore — Actividad de Extensión Lab 15/16.
//  Colección: /products/{productId}/reviews/{uid}
//  El documento usa el UID como ID para garantizar una reseña por usuario
//  (refuerza la Security Rule: reviewId == request.auth.uid).
// ============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/product_review_model.dart';

abstract class ReviewsDataSource {
  Stream<List<ProductReviewModel>> watchReviews(String productId);
  Future<void> addReview(String productId, ProductReviewModel review);
}

class ReviewsRemoteDataSourceImpl implements ReviewsDataSource {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  ReviewsRemoteDataSourceImpl({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
  })  : _firestore = firestore,
        _auth = auth;

  CollectionReference<Map<String, dynamic>> _ref(String productId) =>
      _firestore.collection('products').doc(productId).collection('reviews');

  // ── Lectura en tiempo real ────────────────────────────────────────────────

  @override
  Stream<List<ProductReviewModel>> watchReviews(String productId) {
    return _ref(productId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map(ProductReviewModel.fromFirestore).toList());
  }

  // ── Escritura (doc ID == uid → una reseña por usuario) ───────────────────

  @override
  Future<void> addReview(String productId, ProductReviewModel review) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('Usuario no autenticado');
    if (!review.isValid) {
      throw Exception(
          'Reseña inválida: rating debe ser 1-5 y comentario ≥ 10 caracteres');
    }
    await _ref(productId).doc(uid).set(review.toMap());
  }
}
