// ============================================================================
//  core/database/tables/app_tables.dart
//
//  Historial de versiones:
//    v1 → tablas iniciales (Products sin rating, Artisans, Favorites,
//         SyncQueue, CachedUsers)
//    v2 → añade columna `rating` nullable a Products
//    v3 → añade columna `review_count` a Products
//    v4 → rediseño de SyncQueue (columnas genéricas offline-first)
//    v5 → añade `retry_count` a SyncQueue; añade tabla Orders
// ============================================================================

import 'package:drift/drift.dart';

// ── Tabla: products ──────────────────────────────────────────────────────────
class Products extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  RealColumn get price => real()();
  TextColumn get category => text().withDefault(const Constant('otro'))();
  TextColumn get imageUrl => text().withDefault(const Constant(''))();
  IntColumn get stock => integer().withDefault(const Constant(0))();
  TextColumn get artisan => text().withDefault(const Constant(''))();
  TextColumn get origin => text().withDefault(const Constant(''))();
  RealColumn get rating => real().nullable()();
  IntColumn get reviewCount => integer().withDefault(const Constant(0))();
  IntColumn get cachedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

// ── Tabla: artisans ──────────────────────────────────────────────────────────
class Artisans extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get email => text().withDefault(const Constant(''))();
  TextColumn get phone => text().withDefault(const Constant(''))();
  IntColumn get yearsOfExperience =>
      integer().withDefault(const Constant(0))();
  IntColumn get cachedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

// ── Tabla: favorites ─────────────────────────────────────────────────────────
class Favorites extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId => integer().unique()();
  TextColumn get productName => text()();
  IntColumn get addedAt => integer()();
}

// ── Tabla: sync_queue ────────────────────────────────────────────────────────
// v4: columnas rediseñadas para operaciones genéricas offline-first
// v5: añade retry_count para reintentos automáticos
@DataClassName('SyncQueueItem')
class SyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get operation => text()(); // 'INSERT', 'DELETE', 'UPDATE'
  TextColumn get entityType => text()(); // 'favorite', 'order', etc.
  IntColumn get entityId => integer()();
  TextColumn get payload => text().nullable()();
  TextColumn get status =>
      text().withDefault(const Constant('pending'))(); // 'pending' | 'done'
  IntColumn get retryCount =>
      integer().withDefault(const Constant(0))(); // v5
  IntColumn get createdAt => integer()();
}

// ── Tabla: cached_users ──────────────────────────────────────────────────────
class CachedUsers extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get email => text()();
  TextColumn get role => text().withDefault(const Constant('customer'))();
  IntColumn get cachedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

// ── Tabla: location_history (v6 — Lab 17 Extensión) ─────────────────────────
// Almacena el historial de posiciones GPS asociadas al userId de Firebase.
@DataClassName('LocationHistoryItem')
class LocationHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get userId => text()(); // UID de Firebase Auth
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  RealColumn get accuracy => real().nullable()();
  RealColumn get altitude => real().nullable()();
  IntColumn get timestamp => integer()(); // millisecondsSinceEpoch
}

// ── Tabla: orders (v5 — Actividad de Extensión) ──────────────────────────────
@DataClassName('OrderItem')
class Orders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get firestoreId => text().nullable()(); // null hasta sincronizar
  TextColumn get buyerId => text()(); // UID de Firebase
  TextColumn get artisanId =>
      text().withDefault(const Constant(''))();
  IntColumn get productId => integer()();
  TextColumn get productName => text()();
  RealColumn get price => real()();
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  TextColumn get status =>
      text().withDefault(const Constant('pending'))(); // 'pending'|'completed'|'cancelled'
  IntColumn get createdAt => integer()();
  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending'))(); // 'pending'|'synced'
}
