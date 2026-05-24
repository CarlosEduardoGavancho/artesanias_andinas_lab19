// ============================================================================
//  test/core/database/migration_test.dart
//
//  Pruebas de migración de base de datos v2 → v3.
//
//  Estrategia:
//    • Se abre una BD SQLite en memoria con el esquema v2 (raw SQL).
//    • Se establece user_version = 2 para que Drift detecte la versión.
//    • Se abre la misma BD como AppDatabase (v3) → Drift ejecuta onUpgrade.
//    • Se verifica que los datos previos persistan y las nuevas columnas
//      existan con sus valores por defecto correctos.
// ============================================================================

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw_sqlite3;

import 'package:artesanias_andinas_lab13/core/database/app_database.dart';

// ── Helper ────────────────────────────────────────────────────────────────────

AppDatabase _buildV2Database() {
  final rawDb = raw_sqlite3.sqlite3.openInMemory();
  final now = DateTime.now().millisecondsSinceEpoch;

  // ── Schema v2 ──────────────────────────────────────────────────────────────
  rawDb.execute('''
    CREATE TABLE products (
      id         INTEGER NOT NULL,
      name       TEXT    NOT NULL,
      description TEXT   NOT NULL DEFAULT '',
      price      REAL    NOT NULL,
      category   TEXT    NOT NULL DEFAULT 'otro',
      image_url  TEXT    NOT NULL DEFAULT '',
      stock      INTEGER NOT NULL DEFAULT 0,
      artisan    TEXT    NOT NULL DEFAULT '',
      origin     TEXT    NOT NULL DEFAULT '',
      rating     REAL,
      cached_at  INTEGER NOT NULL,
      PRIMARY KEY (id)
    )
  ''');

  rawDb.execute('''
    CREATE TABLE artisans (
      id                   INTEGER NOT NULL,
      name                 TEXT    NOT NULL,
      email                TEXT    NOT NULL DEFAULT '',
      phone                TEXT    NOT NULL DEFAULT '',
      years_of_experience  INTEGER NOT NULL DEFAULT 0,
      cached_at            INTEGER NOT NULL,
      PRIMARY KEY (id)
    )
  ''');

  rawDb.execute('''
    CREATE TABLE favorites (
      id           INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      product_id   INTEGER NOT NULL UNIQUE,
      product_name TEXT    NOT NULL,
      added_at     INTEGER NOT NULL
    )
  ''');

  rawDb.execute('''
    CREATE TABLE sync_queue (
      id           INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      action       TEXT    NOT NULL,
      product_id   INTEGER NOT NULL,
      product_name TEXT,
      created_at   INTEGER NOT NULL,
      synced       INTEGER NOT NULL DEFAULT 0
    )
  ''');

  rawDb.execute('''
    CREATE TABLE cached_users (
      id        TEXT NOT NULL,
      name      TEXT NOT NULL,
      email     TEXT NOT NULL,
      role      TEXT NOT NULL DEFAULT 'customer',
      cached_at INTEGER NOT NULL,
      PRIMARY KEY (id)
    )
  ''');

  // ── Datos de prueba v2 ─────────────────────────────────────────────────────
  rawDb.execute('''
    INSERT INTO products (id, name, description, price, category, cached_at)
    VALUES (1, 'Manta Andina', 'Tejida a mano', 120.0, 'textiles', $now)
  ''');
  rawDb.execute('''
    INSERT INTO products (id, name, price, rating, cached_at)
    VALUES (2, 'Cerámica Inca', 85.0, 4.5, $now)
  ''');
  rawDb.execute('''
    INSERT INTO artisans (id, name, email, years_of_experience, cached_at)
    VALUES (1, 'María Quispe', 'maria@artesanias.pe', 15, $now)
  ''');
  rawDb.execute('''
    INSERT INTO favorites (product_id, product_name, added_at)
    VALUES (1, 'Manta Andina', $now)
  ''');

  rawDb.execute('PRAGMA user_version = 2');

  return AppDatabase.forTesting(NativeDatabase.opened(rawDb));
}

// ─────────────────────────────────────────────────────────────────────────────

void main() {
  group('Migración v2 → v3', () {
    late AppDatabase db;

    setUp(() => db = _buildV2Database());
    tearDown(() => db.close());

    test('los productos v2 persisten después de la migración', () async {
      final products = await db.productsDao.getAllProducts();

      expect(products.length, 2);
      expect(products.map((p) => p.name),
          containsAll(['Manta Andina', 'Cerámica Inca']));
    });

    test('los productos migrados tienen reviewCount = 0 por defecto', () async {
      final products = await db.productsDao.getAllProducts();

      for (final p in products) {
        expect(p.reviewCount, 0,
            reason: '${p.name} debe tener reviewCount=0 tras migración');
      }
    });

    test('los datos numéricos de productos se preservan sin pérdida', () async {
      final manta = (await db.productsDao.getAllProducts())
          .firstWhere((p) => p.id == 1);

      expect(manta.price, 120.0);
      expect(manta.category, 'textiles');
      expect(manta.description, 'Tejida a mano');
    });

    test('rating nullable se preserva en productos v2', () async {
      final ceramica = (await db.productsDao.getAllProducts())
          .firstWhere((p) => p.id == 2);

      expect(ceramica.rating, 4.5);
    });

    test('los artesanos v2 persisten tras la migración', () async {
      final artisans = await db.artisansDao.getAllArtisans();

      expect(artisans.length, 1);
      expect(artisans.first.name, 'María Quispe');
      expect(artisans.first.yearsOfExperience, 15);
    });

    test('los favoritos v2 persisten tras la migración', () async {
      final favs = await db.favoritesDao.getAllFavorites();

      expect(favs.length, 1);
      expect(favs.first.productName, 'Manta Andina');
    });
  });
}
