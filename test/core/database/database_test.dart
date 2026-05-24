// ============================================================================
//  test/core/database/database_test.dart
//
//  Pruebas unitarias para la base de datos Drift (Lab 11 / Lab 13).
//  Usa NativeDatabase.memory() para aislar cada test sin tocar disco.
// ============================================================================

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artesanias_andinas_lab13/core/database/app_database.dart';
import 'package:artesanias_andinas_lab13/core/security/encryption_service.dart';

AppDatabase _openTestDb() =>
    AppDatabase.forTesting(NativeDatabase.memory());

void main() {
  // ── ProductsDao ────────────────────────────────────────────────────────────
  group('ProductsDao', () {
    late AppDatabase db;

    setUp(() => db = _openTestDb());
    tearDown(() => db.close());

    test('insert y consulta de un producto', () async {
      await db.productsDao.insertProduct(ProductsCompanion(
        id: const Value(1),
        name: const Value('Manta Andina'),
        price: const Value(120.0),
        cachedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ));

      final products = await db.productsDao.getAllProducts();
      expect(products.length, 1);
      expect(products.first.name, 'Manta Andina');
      expect(products.first.price, 120.0);
    });

    test('getProductById retorna null si no existe', () async {
      final result = await db.productsDao.getProductById(999);
      expect(result, isNull);
    });

    test('clearAndInsertAll reemplaza todos los productos', () async {
      await db.productsDao.insertProducts([
        ProductsCompanion(
          id: const Value(1),
          name: const Value('Producto A'),
          price: const Value(50.0),
          cachedAt: Value(DateTime.now().millisecondsSinceEpoch),
        ),
        ProductsCompanion(
          id: const Value(2),
          name: const Value('Producto B'),
          price: const Value(80.0),
          cachedAt: Value(DateTime.now().millisecondsSinceEpoch),
        ),
      ]);

      await db.productsDao.clearAndInsertAll([
        ProductsCompanion(
          id: const Value(3),
          name: const Value('Producto C'),
          price: const Value(200.0),
          cachedAt: Value(DateTime.now().millisecondsSinceEpoch),
        ),
      ]);

      final products = await db.productsDao.getAllProducts();
      expect(products.length, 1);
      expect(products.first.id, 3);
    });

    test('deleteAllProducts vacía la tabla', () async {
      await db.productsDao.insertProduct(ProductsCompanion(
        id: const Value(1),
        name: const Value('Textil'),
        price: const Value(90.0),
        cachedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ));

      await db.productsDao.deleteAllProducts();
      final products = await db.productsDao.getAllProducts();
      expect(products, isEmpty);
    });

    test('watchAllProducts emite lista actualizada', () async {
      final stream = db.productsDao.watchAllProducts();

      await db.productsDao.insertProduct(ProductsCompanion(
        id: const Value(10),
        name: const Value('Cerámica'),
        price: const Value(60.0),
        cachedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ));

      final emitted = await stream.first;
      expect(emitted.any((p) => p.id == 10), isTrue);
    });
  });

  // ── ArtisansDao ───────────────────────────────────────────────────────────
  group('ArtisansDao', () {
    late AppDatabase db;

    setUp(() => db = _openTestDb());
    tearDown(() => db.close());

    test('insert y consulta de artesano', () async {
      await db.artisansDao.insertArtisan(ArtisansCompanion(
        id: const Value(1),
        name: const Value('María Quispe'),
        email: const Value('maria@artesanias.pe'),
        phone: const Value('987654321'),
        yearsOfExperience: const Value(12),
        cachedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ));

      final artisans = await db.artisansDao.getAllArtisans();
      expect(artisans.length, 1);
      expect(artisans.first.name, 'María Quispe');
      expect(artisans.first.yearsOfExperience, 12);
    });

    test('getArtisanById retorna null si no existe', () async {
      final result = await db.artisansDao.getArtisanById(999);
      expect(result, isNull);
    });

    test('deleteAllArtisans vacía la tabla', () async {
      await db.artisansDao.insertArtisan(ArtisansCompanion(
        id: const Value(1),
        name: const Value('Juan Mamani'),
        cachedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ));

      await db.artisansDao.deleteAllArtisans();
      final artisans = await db.artisansDao.getAllArtisans();
      expect(artisans, isEmpty);
    });
  });

  // ── FavoritesDao ──────────────────────────────────────────────────────────
  group('FavoritesDao', () {
    late AppDatabase db;

    setUp(() => db = _openTestDb());
    tearDown(() => db.close());

    test('addFavorite e isFavorite funcionan correctamente', () async {
      // Lab 13: addFavorite(int productId, String productName)
      await db.favoritesDao.addFavorite(42, 'Poncho Cusqueño');

      final isFav = await db.favoritesDao.isFavorite(42);
      expect(isFav, isTrue);

      final notFav = await db.favoritesDao.isFavorite(99);
      expect(notFav, isFalse);
    });

    test('getAllFavorites devuelve todos los favoritos', () async {
      await db.favoritesDao.addFavorite(1, 'Manta');
      await db.favoritesDao.addFavorite(2, 'Cerámica');

      final favorites = await db.favoritesDao.getAllFavorites();
      expect(favorites.length, 2);
    });

    test('removeFavorite elimina el favorito correctamente', () async {
      await db.favoritesDao.addFavorite(5, 'Joyería');
      await db.favoritesDao.removeFavorite(5);

      final isFav = await db.favoritesDao.isFavorite(5);
      expect(isFav, isFalse);
    });

    test('watchAllFavorites emite cambios reactivamente', () async {
      final stream = db.favoritesDao.watchAllFavorites();

      await db.favoritesDao.addFavorite(7, 'Tapiz');

      final emitted = await stream.first;
      expect(emitted.any((f) => f.productId == 7), isTrue);
    });
  });

  // ── SyncQueueDao ──────────────────────────────────────────────────────────
  // Lab 13: esquema rediseñado con columnas genéricas offline-first
  // (operation, entityType, entityId, payload, status) en lugar del
  // esquema antiguo (action, productId, productName, synced).
  group('SyncQueueDao', () {
    late AppDatabase db;

    setUp(() => db = _openTestDb());
    tearDown(() => db.close());

    test('enqueue y getPending retornan operaciones pendientes', () async {
      await db.syncQueueDao.enqueue(
        operation: 'INSERT',
        entityType: 'favorite',
        entityId: 10,
        payload: '{"product_id":10}',
      );

      final pending = await db.syncQueueDao.getPending();
      expect(pending.length, 1);
      expect(pending.first.operation, 'INSERT');
      expect(pending.first.entityType, 'favorite');
      expect(pending.first.status, 'pending');
    });

    test('markDone cambia status a done y desaparece de getPending', () async {
      await db.syncQueueDao.enqueue(
        operation: 'DELETE',
        entityType: 'favorite',
        entityId: 20,
      );

      final items = await db.syncQueueDao.getAll();
      final id = items.first.id;

      await db.syncQueueDao.markDone(id);

      final pending = await db.syncQueueDao.getPending();
      expect(pending, isEmpty);
    });

    test('clearDone elimina solo los ítems completados', () async {
      await db.syncQueueDao.enqueue(
        operation: 'INSERT',
        entityType: 'favorite',
        entityId: 1,
      );
      await db.syncQueueDao.enqueue(
        operation: 'DELETE',
        entityType: 'favorite',
        entityId: 2,
      );

      final all = await db.syncQueueDao.getAll();
      await db.syncQueueDao.markDone(all.first.id);
      await db.syncQueueDao.clearDone();

      final remaining = await db.syncQueueDao.getAll();
      expect(remaining.length, 1);
      expect(remaining.first.status, 'pending');
    });
  });

  // ── CachedUsersDao ────────────────────────────────────────────────────────
  group('CachedUsersDao', () {
    late AppDatabase db;

    setUp(() => db = _openTestDb());
    tearDown(() => db.close());

    test('insertUser y getUserById', () async {
      await db.cachedUsersDao.insertUser(CachedUsersCompanion(
        id: const Value('user-001'),
        name: const Value('Ana Torres'),
        email: const Value('ana@test.com'),
        role: const Value('customer'),
        cachedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ));

      final user = await db.cachedUsersDao.getUserById('user-001');
      expect(user, isNotNull);
      expect(user!.name, 'Ana Torres');
      expect(user.email, 'ana@test.com');
    });

    test('deleteAllUsers vacía la tabla', () async {
      await db.cachedUsersDao.insertUser(CachedUsersCompanion(
        id: const Value('u1'),
        name: const Value('Test User'),
        email: const Value('test@test.com'),
        cachedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ));

      await db.cachedUsersDao.deleteAllUsers();
      final user = await db.cachedUsersDao.getUserById('u1');
      expect(user, isNull);
    });
  });

  // ── Migración v2 v3 ───────────────────────────────────────────────────────
  group('Migración v2 v3', () {
    late AppDatabase db;

    setUp(() => db = _openTestDb());
    tearDown(() => db.close());

    test('updateRatingAndCount actualiza rating y reviewCount correctamente',
        () async {
      await db.productsDao.insertProduct(ProductsCompanion(
        id: const Value(1),
        name: const Value('Manta Andina'),
        price: const Value(120.0),
        cachedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ));

      final updated = await db.productsDao.updateRatingAndCount(1, 4.7, 23);
      expect(updated, isTrue);

      final p = await db.productsDao.getProductById(1);
      expect(p!.rating, 4.7);
      expect(p.reviewCount, 23);
    });

    test('reviewCount por defecto es 0 en productos nuevos', () async {
      await db.productsDao.insertProduct(ProductsCompanion(
        id: const Value(2),
        name: const Value('Cerámica Inca'),
        price: const Value(85.0),
        cachedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ));

      final p = await db.productsDao.getProductById(2);
      expect(p!.reviewCount, 0);
    });
  });

  // ── EncryptionService ─────────────────────────────────────────────────────
  group('EncryptionService', () {
    late EncryptionService svc;

    setUp(() => svc = EncryptionService(secretKey: 'test_secret_key'));

    test('encrypt y decrypt son inversos', () {
      const original = 'texto-secreto-123';
      final encrypted = svc.encrypt(original);
      final decrypted = svc.decrypt(encrypted);
      expect(decrypted, original);
    });

    test('texto cifrado es diferente al original', () {
      const original = 'datos_sensibles';
      expect(svc.encrypt(original), isNot(equals(original)));
    });

    test('hashData produce el mismo hash para la misma entrada', () {
      const data = 'artesanias@andinas.pe';
      expect(svc.hashData(data), equals(svc.hashData(data)));
    });

    test('verifyHash valida correctamente', () {
      const data = 'token_secreto';
      final hash = svc.hashData(data);
      expect(svc.verifyHash(data, hash), isTrue);
      expect(svc.verifyHash('otro_dato', hash), isFalse);
    });
  });
}
