// ============================================================================
//  core/database/daos/orders_dao.dart  (Lab 16 — Actividad de Extensión)
//
//  DAO para la tabla orders. Patrón Offline-First:
//    1. Insertar en local (Drift) inmediatamente.
//    2. Encolar en sync_queue.
//    3. SyncService procesa la cola al recuperar conectividad.
// ============================================================================

import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/app_tables.dart';

part 'orders_dao.g.dart';

@DriftAccessor(tables: [Orders])
class OrdersDao extends DatabaseAccessor<AppDatabase> with _$OrdersDaoMixin {
  OrdersDao(super.db);

  // ── Escritura ─────────────────────────────────────────────────────────────

  Future<int> insertOrder(OrdersCompanion order) =>
      into(orders).insert(order);

  Future<void> markSynced(int localId, String firestoreId) =>
      (update(orders)..where((t) => t.id.equals(localId))).write(
        OrdersCompanion(
          firestoreId: Value(firestoreId),
          syncStatus: const Value('synced'),
        ),
      );

  // ── Lectura ───────────────────────────────────────────────────────────────

  Stream<List<OrderItem>> watchOrdersByBuyer(String buyerId) =>
      (select(orders)
            ..where((t) => t.buyerId.equals(buyerId))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .watch();

  Future<List<OrderItem>> getPendingSync() =>
      (select(orders)..where((t) => t.syncStatus.equals('pending'))).get();

  Future<OrderItem?> getById(int id) =>
      (select(orders)..where((t) => t.id.equals(id))).getSingleOrNull();
}
