// ============================================================================
//  features/products/presentation/controllers/reviews_controller.dart
//
//  StreamProvider.family que escucha las reseñas de un producto en tiempo
//  real. Emite actualizaciones automáticas cuando Firestore cambia.
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection_container.dart';
import '../../data/datasources/reviews_remote_datasource.dart';
import '../../data/models/product_review_model.dart';

/// Escucha en tiempo real las reseñas del producto con [productId].
/// Se actualiza automáticamente cuando alguien agrega o edita una reseña.
final reviewsProvider =
    StreamProvider.family<List<ProductReviewModel>, String>(
  (ref, productId) {
    final dataSource = sl<ReviewsDataSource>();
    return dataSource.watchReviews(productId);
  },
);
