// ============================================================================
//  features/products/data/models/product_firestore_model.dart  (Lab 16)
//
//  Extensión de ProductModel para Firestore.
//  No modifica el archivo original del Lab 09.
// ============================================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import 'product_model.dart';

extension ProductModelFirestoreExt on ProductModel {
  // ── Firestore DocumentSnapshot → ProductModel ─────────────────────────────
  static ProductModel fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ProductModel(
      id: int.tryParse(doc.id) ?? (data['id'] as num?)?.toInt() ?? 0,
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      category: data['category'] as String? ?? 'otro',
      imageUrl:
          data['imageUrl'] as String? ?? data['image'] as String? ?? '',
      stock: (data['stock'] as num?)?.toInt() ?? 0,
      artisan: data['artisan'] as String? ?? 'Artesano Andino',
      origin: data['origin'] as String? ?? 'Cusco',
    );
  }

  // ── ProductModel → Companion de Drift ────────────────────────────────────
  ProductsCompanion toDriftCompanion() => ProductsCompanion(
        id: Value(id),
        name: Value(name),
        description: Value(description),
        price: Value(price),
        category: Value(category),
        imageUrl: Value(imageUrl),
        stock: Value(stock),
        artisan: Value(artisan),
        origin: Value(origin),
        cachedAt: Value(DateTime.now().millisecondsSinceEpoch),
      );

  // ── ProductModel → Firestore Map ──────────────────────────────────────────
  Map<String, dynamic> toFirestoreMap() => {
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'category': category,
        'imageUrl': imageUrl,
        'stock': stock,
        'artisan': artisan,
        'origin': origin,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
