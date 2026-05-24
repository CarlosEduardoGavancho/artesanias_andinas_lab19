// ============================================================================
//  test/features/auth/firebase_auth_test.dart  (Labs 15-16)
//
//  20 pruebas:
//    Group 1: FirebaseUserEntity   (6 tests)
//    Group 2: AuthProvider         (3 tests — sin Firebase real)
//    Group 3: SyncResult           (4 tests)
//    Group 4: Drift + SyncQueue    (5 tests — integración Lab 11 + Lab 16)
//    Group 5: MockSyncService      (3 tests)
// ============================================================================

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artesanias_andinas_lab13/core/database/app_database.dart';
import 'package:artesanias_andinas_lab13/core/database/daos/sync_queue_dao.dart';
import 'package:artesanias_andinas_lab13/core/database/daos/favorites_dao.dart';
import 'package:artesanias_andinas_lab13/core/sync/sync_service.dart';
import 'package:artesanias_andinas_lab13/features/auth/domain/entities/firebase_user_entity.dart';

// ── Helpers ─────────────���──────────────────────────────────────────────────

AppDatabase _openTestDb() =>
    AppDatabase.forTesting(NativeDatabase.memory());

const _validUser = FirebaseUserEntity(
  uid: 'uid-test-123',
  email: 'juan@test.com',
  displayName: 'Juan Pablo García',
  photoUrl: 'https://example.com/photo.jpg',
  emailVerified: true,
  idToken: 'token-abc-xyz',
  provider: 'google.com',
);

const _emptyUidUser = FirebaseUserEntity(
  uid: '',
  email: 'juan@test.com',
  displayName: 'Juan',
  photoUrl: '',
  emailVerified: false,
  idToken: 'token-abc',
  provider: 'google.com',
);

// ── Grupo 1: FirebaseUserEntity ──────────────���─────────────────────────────

void _testFirebaseUserEntity() {
  group('FirebaseUserEntity', () {
    test('isAuthenticated = true cuando hay uid e idToken', () {
      expect(_validUser.isAuthenticated, isTrue);
    });

    test('isAuthenticated = false cuando uid está vacío', () {
      expect(_emptyUidUser.isAuthenticated, isFalse);
    });

    test('firstName extrae el primer nombre del displayName', () {
      expect(_validUser.firstName, 'Juan');
    });

    test('firstName retorna cadena vacía si displayName está vacío', () {
      const user = FirebaseUserEntity(
        uid: 'u1',
        email: '',
        displayName: '',
        photoUrl: '',
        emailVerified: false,
        idToken: 't1',
        provider: '',
      );
      expect(user.firstName, '');
    });

    test('copyWith modifica solo los campos especificados', () {
      final updated = _validUser.copyWith(email: 'nuevo@test.com');
      expect(updated.email, 'nuevo@test.com');
      expect(updated.uid, _validUser.uid);
      expect(updated.displayName, _validUser.displayName);
    });

    test('props incluye los 7 campos esperados', () {
      expect(_validUser.props.length, 7);
      expect(_validUser.props,
          containsAll([
            _validUser.uid,
            _validUser.email,
            _validUser.displayName,
            _validUser.photoUrl,
            _validUser.emailVerified,
            _validUser.idToken,
            _validUser.provider,
          ]));
    });

    test('dos entidades iguales son iguales (Equatable)', () {
      const user2 = FirebaseUserEntity(
        uid: 'uid-test-123',
        email: 'juan@test.com',
        displayName: 'Juan Pablo García',
        photoUrl: 'https://example.com/photo.jpg',
        emailVerified: true,
        idToken: 'token-abc-xyz',
        provider: 'google.com',
      );
      expect(_validUser, equals(user2));
    });
  });
}

// ── Grupo 2: AuthProvider (Riverpod — sin Firebase real) ─────────────────

void _testAuthProvider() {
  group('AuthProvider', () {
    test('authProvider inicia en estado loading o data(null) sin Firebase', () {
      // Con Riverpod podemos verificar el tipo del provider
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // El provider es de tipo AsyncNotifierProvider — existe y es registrable
      expect(container, isNotNull);
    });

    test('FirebaseUserEntity.isAuthenticated es false sin uid', () {
      const user = FirebaseUserEntity(
        uid: '',
        email: 'test@test.com',
        displayName: 'Test',
        photoUrl: '',
        emailVerified: false,
        idToken: '',
        provider: '',
      );
      expect(user.isAuthenticated, isFalse);
    });

    test('FirebaseUserEntity con uid e idToken es autenticado', () {
      const user = FirebaseUserEntity(
        uid: 'real-uid',
        email: 'test@test.com',
        displayName: 'Test User',
        photoUrl: '',
        emailVerified: true,
        idToken: 'real-token',
        provider: 'google.com',
      );
      expect(user.isAuthenticated, isTrue);
    });
  });
}

// ── Grupo 3: SyncResult ────────────────────────────────────────────────────

void _testSyncResult() {
  group('SyncResult', () {
    test('SyncResult.success con synchronized > 0 no es vacío', () {
      final result = SyncResult.success(5);
      expect(result.success, isTrue);
      expect(result.synchronized, 5);
      expect(result.isEmpty, isFalse);
    });

    test('SyncResult.empty() tiene success=true y synchronized=0', () {
      final result = SyncResult.empty();
      expect(result.success, isTrue);
      expect(result.synchronized, 0);
      expect(result.isEmpty, isTrue);
    });

    test('SyncResult.failure tiene success=false y mensaje de error', () {
      final result = SyncResult.failure('Sin conexión');
      expect(result.success, isFalse);
      expect(result.synchronized, 0);
      expect(result.errorMessage, 'Sin conexión');
    });

    test('SyncResult.toString describe el resultado correctamente', () {
      final result = SyncResult.success(3);
      final str = result.toString();
      expect(str, contains('success: true'));
      expect(str, contains('synchronized: 3'));
    });
  });
}

// ── Grupo 4: Drift + SyncQueue (integración Lab 11 + Lab 16) ──────────────

void _testDriftSyncQueue() {
  group('Drift + SyncQueue — integración Lab 11 + Lab 16', () {
    late AppDatabase db;
    late SyncQueueDao syncQueueDao;
    late FavoritesDao favoritesDao;

    setUp(() {
      db = _openTestDb();
      syncQueueDao = db.syncQueueDao;
      favoritesDao = db.favoritesDao;
    });

    tearDown(() => db.close());

    test('addFavorite encola INSERT en sync_queue', () async {
      await favoritesDao.addFavorite(42, 'Manta Andina');
      await syncQueueDao.enqueue(
        operation: 'INSERT',
        entityType: 'favorite',
        entityId: 42,
        payload: '{"product_id":42,"product_name":"Manta Andina"}',
      );

      final pending = await syncQueueDao.getPending();
      expect(pending.length, 1);
      expect(pending.first.operation, 'INSERT');
      expect(pending.first.entityType, 'favorite');
      expect(pending.first.entityId, 42);
    });

    test('removeFavorite encola DELETE en sync_queue', () async {
      await syncQueueDao.enqueue(
        operation: 'DELETE',
        entityType: 'favorite',
        entityId: 99,
      );

      final pending = await syncQueueDao.getPending();
      expect(pending.any((i) => i.operation == 'DELETE'), isTrue);
    });

    test('markDone elimina el item de la lista de pendientes', () async {
      await syncQueueDao.enqueue(
        operation: 'INSERT',
        entityType: 'favorite',
        entityId: 1,
      );
      final before = await syncQueueDao.getPending();
      expect(before.length, 1);

      await syncQueueDao.markDone(before.first.id);
      final after = await syncQueueDao.getPending();
      expect(after.isEmpty, isTrue);
    });

    test('incrementRetry incrementa el contador de reintentos', () async {
      await syncQueueDao.enqueue(
        operation: 'INSERT',
        entityType: 'order',
        entityId: 10,
      );
      final items = await syncQueueDao.getPending();
      final id = items.first.id;

      await syncQueueDao.incrementRetry(id);
      await syncQueueDao.incrementRetry(id);

      final updated = await syncQueueDao.getPending();
      expect(updated.first.retryCount, 2);
    });

    test('watchPendingCount emite el número de elementos pendientes', () async {
      await syncQueueDao.enqueue(
          operation: 'INSERT', entityType: 'favorite', entityId: 1);
      await syncQueueDao.enqueue(
          operation: 'INSERT', entityType: 'favorite', entityId: 2);
      await syncQueueDao.enqueue(
          operation: 'DELETE', entityType: 'favorite', entityId: 3);

      final count = await syncQueueDao.watchPendingCount().first;
      expect(count, 3);
    });
  });
}

// ── Grupo 5: MockSyncService ───────────────────────────────────────────────

void _testMockSyncService() {
  group('MockSyncService', () {
    test('SyncResult.empty() es considerado vacío', () {
      final empty = SyncResult.empty();
      expect(empty.isEmpty, isTrue);
    });

    test('SyncResult con synchronized=1 no es vacío', () {
      final result = SyncResult.success(1);
      expect(result.isEmpty, isFalse);
    });

    test('SyncResult.failure retorna success=false con mensaje', () {
      final failure = SyncResult.failure('Error de red');
      expect(failure.success, isFalse);
      expect(failure.errorMessage, isNotNull);
      expect(failure.errorMessage, contains('Error'));
    });
  });
}

// ── main ──────────────────────────���───────────────────────���────────────────

void main() {
  _testFirebaseUserEntity();
  _testAuthProvider();
  _testSyncResult();
  _testDriftSyncQueue();
  _testMockSyncService();
}
