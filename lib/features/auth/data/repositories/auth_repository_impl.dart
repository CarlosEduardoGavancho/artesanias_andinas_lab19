// ============================================================================
//  features/auth/data/repositories/auth_repository_impl.dart
//
//  Lab 12: El login persiste el token en SecureStorage y los datos del
//  usuario en la tabla cached_users (Drift). El logout limpia ambos.
// ============================================================================

import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart' show Value;

import '../../../../core/database/app_database.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/security/secure_storage_service.dart';
import '../../domain/entities/auth_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final SecureStorageService secureStorage;
  final AppDatabase database;

  const AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.secureStorage,
    required this.database,
  });

  @override
  Future<Either<Failure, AuthEntity>> login(
      String email, String password) async {
    try {
      final model = await remoteDataSource.login(email, password);
      final entity = model.toEntity();

      if (entity.token.isEmpty) {
        return const Left(AuthFailure(message: 'Token de autenticación inválido'));
      }

      // Lab 12: token en almacenamiento seguro cifrado por el SO
      await secureStorage.saveToken(entity.token);
      await secureStorage.saveUserId(entity.id);

      // Lab 11: datos del usuario en caché local (sin token)
      await database.cachedUsersDao.insertUser(CachedUsersCompanion(
        id: Value(entity.id),
        name: Value(entity.name),
        email: Value(entity.email),
        role: Value(entity.role.name),
        cachedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ));

      return Right(entity);
    } on ServerException catch (e) {
      return Left(AuthFailure(message: e.message));
    } catch (e) {
      return Left(AuthFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await remoteDataSource.logout();
      await secureStorage.clearAll();
      await database.cachedUsersDao.deleteAllUsers();
      return const Right(null);
    } on ServerException catch (e) {
      return Left(AuthFailure(message: e.message));
    } catch (e) {
      return Left(AuthFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, AuthEntity?>> getCurrentUser() async {
    try {
      final userId = await secureStorage.getUserId();
      if (userId == null) return const Right(null);

      final token = await secureStorage.getToken();
      if (token == null || token.isEmpty) return const Right(null);

      final cachedUser = await database.cachedUsersDao.getUserById(userId);
      if (cachedUser == null) return const Right(null);

      return Right(AuthEntity(
        id: cachedUser.id,
        name: cachedUser.name,
        email: cachedUser.email,
        role: _mapRole(cachedUser.role),
        token: token,
      ));
    } catch (_) {
      return const Right(null);
    }
  }

  static UserRole _mapRole(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return UserRole.admin;
      case 'artisan':
      case 'artesano':
        return UserRole.artisan;
      default:
        return UserRole.customer;
    }
  }
}
