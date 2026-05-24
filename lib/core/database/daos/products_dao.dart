// ============================================================================
//  core/database/daos/products_dao.dart  (Lab 11)
// ============================================================================

import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/app_tables.dart';

part 'products_dao.g.dart';

@DriftAccessor(tables: [Products])
class ProductsDao extends DatabaseAccessor<AppDatabase>
    with _$ProductsDaoMixin {
  ProductsDao(super.db);

  // ── Lectura reactiva ──────────────────────────────────────────────────────
  Stream<List<Product>> watchAllProducts() => select(products).watch();

  Stream<List<Product>> watchProductsByCategory(String category) =>
      (select(products)..where((t) => t.category.equals(category))).watch();

  // ── Lectura simple ────────────────────────────────────────────────────────
  Future<List<Product>> getAllProducts() => select(products).get();

  Future<Product?> getProductById(int id) =>
      (select(products)..where((t) => t.id.equals(id))).getSingleOrNull();

  // ── Escritura ─────────────────────────────────────────────────────────────
  Future<void> insertProduct(ProductsCompanion product) =>
      into(products).insertOnConflictUpdate(product);

  Future<void> insertProducts(List<ProductsCompanion> items) =>
      batch((b) => b.insertAllOnConflictUpdate(products, items));

  Future<void> clearAndInsertAll(List<ProductsCompanion> items) =>
      transaction(() async {
        await delete(products).go();
        await batch((b) => b.insertAllOnConflictUpdate(products, items));
      });

  // ── Calificaciones (v3) ──────────────────────────────────────────────────

  Future<bool> updateRatingAndCount(
      int productId, double rating, int count) async {
    final rowsAffected =
        await (update(products)..where((t) => t.id.equals(productId))).write(
      ProductsCompanion(
        rating: Value(rating),
        reviewCount: Value(count),
      ),
    );
    return rowsAffected > 0;
  }

  // ── Eliminación ───────────────────────────────────────────────────────────
  Future<int> deleteAllProducts() => delete(products).go();

  Future<int> deleteProductById(int id) =>
      (delete(products)..where((t) => t.id.equals(id))).go();
}
