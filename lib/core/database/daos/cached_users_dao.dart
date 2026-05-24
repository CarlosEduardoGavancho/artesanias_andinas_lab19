// ============================================================================
//  core/database/daos/cached_users_dao.dart  (Lab 12)
//
//  DAO para la tabla cached_users. Guarda datos de sesión del usuario.
//  El token JWT se almacena en flutter_secure_storage (no en esta tabla).
// ============================================================================

import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/app_tables.dart';

part 'cached_users_dao.g.dart';

@DriftAccessor(tables: [CachedUsers])
class CachedUsersDao extends DatabaseAccessor<AppDatabase>
    with _$CachedUsersDaoMixin {
  CachedUsersDao(super.db);

  // ── Lectura ───────────────────────────────────────────────────────────────
  Future<CachedUser?> getUserById(String id) =>
      (select(cachedUsers)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<CachedUser>> getAllUsers() => select(cachedUsers).get();

  // ── Escritura ─────────────────────────────────────────────────────────────
  Future<void> insertUser(CachedUsersCompanion user) =>
      into(cachedUsers).insertOnConflictUpdate(user);

  // ── Eliminación ───────────────────────────────────────────────────────────
  Future<int> deleteUser(String id) =>
      (delete(cachedUsers)..where((t) => t.id.equals(id))).go();

  Future<int> deleteAllUsers() => delete(cachedUsers).go();
}
