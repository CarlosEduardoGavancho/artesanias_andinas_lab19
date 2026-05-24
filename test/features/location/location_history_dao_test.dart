// ============================================================================
//  test/features/location/location_history_dao_test.dart
//
//  Tests de integración para LocationHistoryDao (Lab 17 — Extensión).
//  Usa NativeDatabase.memory() para aislar cada test sin tocar disco.
//  Verifica inserción y recuperación del historial GPS con Drift in-memory.
// ============================================================================

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artesanias_andinas_lab13/core/database/app_database.dart';

AppDatabase _openTestDb() => AppDatabase.forTesting(NativeDatabase.memory());

void main() {
  group('LocationHistoryDao — Drift in-memory', () {
    late AppDatabase db;

    setUp(() => db = _openTestDb());
    tearDown(() => db.close());

    // ── Test 1: Insertar una posición GPS ──────────────────────────────────
    test('insertPosition guarda correctamente una posición en la BD', () async {
      const userId = 'test-user-firebase-uid';
      final now = DateTime(2026, 5, 17, 10, 0, 0);

      await db.locationHistoryDao.insertPosition(
        LocationHistoryCompanion(
          userId: const Value(userId),
          latitude: const Value(-13.5319),
          longitude: const Value(-71.9675),
          accuracy: const Value(12.5),
          altitude: const Value(3399.0),
          timestamp: Value(now.millisecondsSinceEpoch),
        ),
      );

      // Recuperar el historial y verificar la inserción
      final history = await db.locationHistoryDao
          .watchHistory(userId)
          .first;

      expect(history.length, 1);
      expect(history.first.userId, userId);
      expect(history.first.latitude, -13.5319);
      expect(history.first.longitude, -71.9675);
      expect(history.first.accuracy, 12.5);
      expect(history.first.altitude, 3399.0);
      expect(history.first.timestamp, now.millisecondsSinceEpoch);
    });

    // ── Test 2: Recuperar historial filtrado por userId ────────────────────
    test('watchHistory retorna solo posiciones del userId correcto', () async {
      const userA = 'user-a-uid';
      const userB = 'user-b-uid';
      final base = DateTime(2026, 5, 17);

      // Insertar 2 posiciones para userA y 1 para userB
      await db.locationHistoryDao.insertPosition(LocationHistoryCompanion(
        userId: const Value(userA),
        latitude: const Value(-13.5319),
        longitude: const Value(-71.9675),
        timestamp: Value(base.millisecondsSinceEpoch),
      ));
      await db.locationHistoryDao.insertPosition(LocationHistoryCompanion(
        userId: const Value(userA),
        latitude: const Value(-13.5325),
        longitude: const Value(-71.9680),
        timestamp: Value(base.add(const Duration(minutes: 1)).millisecondsSinceEpoch),
      ));
      await db.locationHistoryDao.insertPosition(LocationHistoryCompanion(
        userId: const Value(userB),
        latitude: const Value(-13.6000),
        longitude: const Value(-72.0000),
        timestamp: Value(base.add(const Duration(minutes: 2)).millisecondsSinceEpoch),
      ));

      // watchHistory(userA) solo debe retornar las 2 posiciones de userA
      final historyA = await db.locationHistoryDao.watchHistory(userA).first;
      expect(historyA.length, 2);
      expect(historyA.every((item) => item.userId == userA), isTrue);

      // watchHistory(userB) solo debe retornar la 1 posición de userB
      final historyB = await db.locationHistoryDao.watchHistory(userB).first;
      expect(historyB.length, 1);
      expect(historyB.first.latitude, -13.6000);
    });
  });
}
