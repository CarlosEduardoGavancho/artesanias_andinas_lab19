// ============================================================================
//  core/database/daos/artisans_dao.dart  (Lab 11)
// ============================================================================

import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/app_tables.dart';

part 'artisans_dao.g.dart';

@DriftAccessor(tables: [Artisans])
class ArtisansDao extends DatabaseAccessor<AppDatabase>
    with _$ArtisansDaoMixin {
  ArtisansDao(super.db);

  // ── Lectura reactiva ──────────────────────────────────────────────────────
  Stream<List<Artisan>> watchAllArtisans() => select(artisans).watch();

  // ── Lectura simple ────────────────────────────────────────────────────────
  Future<List<Artisan>> getAllArtisans() => select(artisans).get();

  Future<Artisan?> getArtisanById(int id) =>
      (select(artisans)..where((t) => t.id.equals(id))).getSingleOrNull();

  // ── Escritura ─────────────────────────────────────────────────────────────
  Future<void> insertArtisan(ArtisansCompanion artisan) =>
      into(artisans).insertOnConflictUpdate(artisan);

  Future<void> insertArtisans(List<ArtisansCompanion> items) =>
      batch((b) => b.insertAllOnConflictUpdate(artisans, items));

  Future<void> clearAndInsertAll(List<ArtisansCompanion> items) =>
      transaction(() async {
        await delete(artisans).go();
        await batch((b) => b.insertAllOnConflictUpdate(artisans, items));
      });

  // ── Eliminación ───────────────────────────────────────────────────────────
  Future<int> deleteAllArtisans() => delete(artisans).go();
}
