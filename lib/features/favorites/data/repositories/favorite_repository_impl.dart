// ============================================================================
//  features/favorites/data/repositories/favorite_repository_impl.dart
//
//  Lab 16: Patrón Write-Through + Offline Queue.
//    1. Siempre escribe en Drift (local) → respuesta inmediata.
//    2. Si hay red → sincroniza con Firestore en background.
//    3. Si no hay red → encola en sync_queue para cuando vuelva la conexión.
// ============================================================================

import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/database/daos/sync_queue_dao.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/sync/sync_service.dart';
import '../../domain/entities/favorite_entity.dart';
import '../../domain/repositories/favorite_repository.dart';
import '../datasources/favorite_local_datasource.dart';

class FavoriteRepositoryImpl implements FavoriteRepository {
  final FavoriteLocalDataSource localDataSource;
  final SyncQueueDao syncQueueDao;
  final Connectivity connectivity;
  final SyncService? syncService; // nullable para compatibilidad sin Firebase

  const FavoriteRepositoryImpl({
    required this.localDataSource,
    required this.syncQueueDao,
    required this.connectivity,
    this.syncService,
  });

  Future<bool> _isOffline() async {
    final results = await connectivity.checkConnectivity();
    return results.contains(ConnectivityResult.none) || results.isEmpty;
  }

  @override
  Future<Either<Failure, List<FavoriteEntity>>> getFavorites() async {
    try {
      final models = await localDataSource.getFavorites();
      return Right(models.map((m) => m.toEntity()).toList());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, bool>> isFavorite(int productId) async {
    try {
      final result = await localDataSource.isFavorite(productId);
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, void>> addFavorite(
      int productId, String productName) async {
    try {
      // 1. Guardar en Drift (garantía offline)
      await localDataSource.addFavorite(productId, productName);

      if (await _isOffline()) {
        // 2a. Sin red → encolar en sync_queue
        await syncQueueDao.enqueue(
          operation: 'INSERT',
          entityType: 'favorite',
          entityId: productId,
          payload: json.encode({
            'product_id': productId,
            'product_name': productName,
          }),
        );
      } else {
        // 2b. Con red → sincronizar a Firestore en background
        syncService?.syncFavoriteToCloud(productId, productName);
      }

      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    } catch (e) {
      return Left(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> removeFavorite(int productId) async {
    try {
      // 1. Eliminar de Drift
      await localDataSource.removeFavorite(productId);

      if (await _isOffline()) {
        // 2a. Sin red → encolar eliminación
        await syncQueueDao.enqueue(
          operation: 'DELETE',
          entityType: 'favorite',
          entityId: productId,
        );
      } else {
        // 2b. Con red → eliminar de Firestore en background
        syncService?.removeFavoriteFromCloud(productId);
      }

      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    } catch (e) {
      return Left(DatabaseFailure(message: e.toString()));
    }
  }
}
