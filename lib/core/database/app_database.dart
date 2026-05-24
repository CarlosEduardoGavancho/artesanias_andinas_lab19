// ============================================================================
//  core/database/app_database.dart
//
//  Historial de esquemas:
//    v1 → tablas iniciales
//    v2 → añade `rating` a products
//    v3 → añade `review_count` a products
//    v4 → rediseño de sync_queue (columnas genéricas)
//    v5 → añade `retry_count` a sync_queue; añade tabla orders
//    v6 → añade tabla location_history (Lab 17 — Extensión)
//
//  Regenerar código:
//    dart run build_runner build --delete-conflicting-outputs
// ============================================================================

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/app_tables.dart';
import 'daos/products_dao.dart';
import 'daos/artisans_dao.dart';
import 'daos/favorites_dao.dart';
import 'daos/sync_queue_dao.dart';
import 'daos/cached_users_dao.dart';
import 'daos/orders_dao.dart';
import 'daos/location_history_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Products, Artisans, Favorites, SyncQueue, CachedUsers, Orders, LocationHistory],
  daos: [
    ProductsDao,
    ArtisansDao,
    FavoritesDao,
    SyncQueueDao,
    CachedUsersDao,
    OrdersDao,
    LocationHistoryDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_products_category '
            'ON products(category)',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_sync_queue_status '
            'ON sync_queue(status)',
          );
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.addColumn(products, products.rating);
          }
          if (from < 3) {
            await m.addColumn(products, products.reviewCount);
          }
          if (from < 4) {
            await customStatement('DROP TABLE IF EXISTS sync_queue');
            await m.createTable(syncQueue);
          }
          if (from < 5) {
            // Añade retry_count a sync_queue si viene de v4
            if (from >= 4) {
              await m.addColumn(syncQueue, syncQueue.retryCount);
            }
            // Crea tabla orders
            await m.createTable(orders);
          }
          if (from < 6) {
            // Crea tabla location_history (Lab 17 — Extensión)
            await m.createTable(locationHistory);
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_location_history_user '
              'ON location_history(user_id)',
            );
          }
        },
      );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'artesanias_andinas_db');
  }
}
