// ============================================================================
//  core/database/daos/sync_queue_dao.dart  (Lab 11 / Lab 16)
//
//  v5: añade incrementRetry() y watchPendingCount().
// ============================================================================

import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/app_tables.dart';

part 'sync_queue_dao.g.dart';

@DriftAccessor(tables: [SyncQueue])
class SyncQueueDao extends DatabaseAccessor<AppDatabase>
    with _$SyncQueueDaoMixin {
  SyncQueueDao(super.db);

  // ── Escritura ─────────────────────────────────────────────────────────────

  Future<void> enqueue({
    required String operation,
    required String entityType,
    required int entityId,
    String? payload,
  }) =>
      into(syncQueue).insert(SyncQueueCompanion(
        operation: Value(operation),
        entityType: Value(entityType),
        entityId: Value(entityId),
        payload: Value(payload),
        createdAt: Value(DateTime.now().millisecondsSinceEpoch),
      ));

  // ── Lectura ───────────────────────────────────────────────────────────────

  Future<List<SyncQueueItem>> getPending() =>
      (select(syncQueue)..where((t) => t.status.equals('pending'))).get();

  Future<List<SyncQueueItem>> getAll() => select(syncQueue).get();

  Stream<List<SyncQueueItem>> watchPending() =>
      (select(syncQueue)..where((t) => t.status.equals('pending'))).watch();

  Stream<int> watchPendingCount() =>
      watchPending().map((items) => items.length);

  // ── Actualización ─────────────────────────────────────────────────────────

  Future<void> markDone(int id) =>
      (update(syncQueue)..where((t) => t.id.equals(id)))
          .write(const SyncQueueCompanion(status: Value('done')));

  Future<void> incrementRetry(int id) async {
    final item = await (select(syncQueue)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (item == null) return;
    await (update(syncQueue)..where((t) => t.id.equals(id))).write(
      SyncQueueCompanion(retryCount: Value(item.retryCount + 1)),
    );
  }

  // ── Eliminación ───────────────────────────────────────────────────────────

  Future<int> clearDone() =>
      (delete(syncQueue)..where((t) => t.status.equals('done'))).go();

  Future<int> deleteAll() => delete(syncQueue).go();
}
