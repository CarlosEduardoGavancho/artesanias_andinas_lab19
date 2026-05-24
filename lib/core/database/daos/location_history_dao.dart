// ============================================================================
//  core/database/daos/location_history_dao.dart  (Lab 17 — Extensión)
//
//  DAO para la tabla location_history.
//  Guarda cada posición GPS del stream continuo junto al userId de Firebase.
// ============================================================================

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/app_tables.dart';

part 'location_history_dao.g.dart';

@DriftAccessor(tables: [LocationHistory])
class LocationHistoryDao extends DatabaseAccessor<AppDatabase>
    with _$LocationHistoryDaoMixin {
  LocationHistoryDao(super.db);

  // ── Escritura ─────────────────────────────────────────────────────────────

  /// Inserta una posición GPS en el historial.
  Future<int> insertPosition(LocationHistoryCompanion entry) =>
      into(locationHistory).insert(entry);

  // ── Lectura ───────────────────────────────────────────────────────────────

  /// Stream reactivo del historial completo de un usuario, ordenado por tiempo.
  Stream<List<LocationHistoryItem>> watchHistory(String userId) =>
      (select(locationHistory)
            ..where((t) => t.userId.equals(userId))
            ..orderBy([(t) => OrderingTerm.asc(t.timestamp)]))
          .watch();

  // ── Borrado ───────────────────────────────────────────────────────────────

  /// Elimina todo el historial GPS de un usuario.
  Future<void> clearHistory(String userId) =>
      (delete(locationHistory)..where((t) => t.userId.equals(userId))).go();
}
