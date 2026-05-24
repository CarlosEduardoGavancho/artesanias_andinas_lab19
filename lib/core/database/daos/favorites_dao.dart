// ============================================================================
//  core/database/daos/favorites_dao.dart  (Lab 11)
// ============================================================================

import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/app_tables.dart';

part 'favorites_dao.g.dart';

@DriftAccessor(tables: [Favorites])
class FavoritesDao extends DatabaseAccessor<AppDatabase>
    with _$FavoritesDaoMixin {
  FavoritesDao(super.db);

  // ── Lectura reactiva (Stream para UI reactiva) ─────────────────────────────
  Stream<List<Favorite>> watchAllFavorites() => select(favorites).watch();

  // ── Lectura simple ────────────────────────────────────────────────────────
  Future<List<Favorite>> getAllFavorites() => select(favorites).get();

  Future<bool> isFavorite(int productId) async {
    final result = await (select(favorites)
          ..where((t) => t.productId.equals(productId)))
        .getSingleOrNull();
    return result != null;
  }

  // ── Escritura ─────────────────────────────────────────────────────────────
  Future<void> addFavorite(int productId, String productName) =>
      into(favorites).insertOnConflictUpdate(FavoritesCompanion(
        productId: Value(productId),
        productName: Value(productName),
        addedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ));

  // ── Alias para compatibilidad con tests ───────────────────────────────────
  Future<List<Favorite>> getAll() => select(favorites).get();

  // ── Eliminación ───────────────────────────────────────────────────────────
  Future<int> removeFavorite(int productId) =>
      (delete(favorites)..where((t) => t.productId.equals(productId))).go();

  Future<int> deleteAllFavorites() => delete(favorites).go();
}
