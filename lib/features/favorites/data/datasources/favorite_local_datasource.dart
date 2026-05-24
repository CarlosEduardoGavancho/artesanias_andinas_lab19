// ============================================================================
//  features/favorites/data/datasources/favorite_local_datasource.dart
//
//  Actualizado (Lab 11): implementación migrada de sqflite a FavoritesDao.
// ============================================================================

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/favorites_dao.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/favorite_model.dart';

abstract class FavoriteLocalDataSource {
  Future<List<FavoriteModel>> getFavorites();
  Future<void> addFavorite(int productId, String productName);
  Future<void> removeFavorite(int productId);
  Future<bool> isFavorite(int productId);
  Stream<List<FavoriteModel>> watchFavorites();
}

class FavoriteLocalDataSourceImpl implements FavoriteLocalDataSource {
  final FavoritesDao _dao;

  const FavoriteLocalDataSourceImpl({required FavoritesDao favoritesDao})
      : _dao = favoritesDao;

  @override
  Future<List<FavoriteModel>> getFavorites() async {
    try {
      final items = await _dao.getAllFavorites();
      return items.map<FavoriteModel>(_toModel).toList();
    } catch (e) {
      throw DatabaseException(message: 'Error al obtener favoritos: $e');
    }
  }

  @override
  Stream<List<FavoriteModel>> watchFavorites() {
    return _dao
        .watchAllFavorites()
        .map((items) => items.map<FavoriteModel>(_toModel).toList());
  }

  @override
  Future<void> addFavorite(int productId, String productName) async {
    try {
      await _dao.addFavorite(productId, productName);
    } catch (e) {
      throw DatabaseException(message: 'Error al agregar favorito: $e');
    }
  }

  @override
  Future<void> removeFavorite(int productId) async {
    try {
      await _dao.removeFavorite(productId);
    } catch (e) {
      throw DatabaseException(message: 'Error al eliminar favorito: $e');
    }
  }

  @override
  Future<bool> isFavorite(int productId) async {
    try {
      return await _dao.isFavorite(productId);
    } catch (e) {
      throw DatabaseException(message: 'Error al verificar favorito: $e');
    }
  }

  // ── Helper ────────────────────────────────────────────────────────────────
  static FavoriteModel _toModel(Favorite f) => FavoriteModel(
        id: f.id,
        productId: f.productId,
        productName: f.productName,
        addedAt: f.addedAt,
      );
}
