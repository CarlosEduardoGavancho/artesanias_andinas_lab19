// ============================================================================
//  features/products/data/datasources/product_local_datasource.dart
//
//  Actualizado (Lab 11): implementación migrada de sqflite a ProductsDao.
// ============================================================================

import 'package:drift/drift.dart' show Value;

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/products_dao.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/product_model.dart';

abstract class ProductLocalDataSource {
  Future<List<ProductModel>> getCachedProducts();
  Future<ProductModel> getCachedProductById(int id);
  Future<void> cacheProducts(List<ProductModel> products);
  Stream<List<ProductModel>> watchCachedProducts();
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  final ProductsDao _dao;

  const ProductLocalDataSourceImpl({required ProductsDao productsDao})
      : _dao = productsDao;

  @override
  Future<List<ProductModel>> getCachedProducts() async {
    try {
      final items = await _dao.getAllProducts();
      if (items.isEmpty) {
        throw const CacheException(message: 'No hay productos en caché');
      }
      return items.map<ProductModel>(_toModel).toList();
    } on CacheException {
      rethrow;
    } catch (e) {
      throw CacheException(message: e.toString());
    }
  }

  @override
  Future<ProductModel> getCachedProductById(int id) async {
    try {
      final item = await _dao.getProductById(id);
      if (item == null) {
        throw CacheException(message: 'Producto #$id no encontrado en caché');
      }
      return _toModel(item);
    } on CacheException {
      rethrow;
    } catch (e) {
      throw CacheException(message: e.toString());
    }
  }

  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    try {
      final companions = products
          .map((p) => ProductsCompanion(
                id: Value(p.id),
                name: Value(p.name),
                description: Value(p.description),
                price: Value(p.price),
                category: Value(p.category),
                imageUrl: Value(p.imageUrl),
                stock: Value(p.stock),
                artisan: Value(p.artisan),
                origin: Value(p.origin),
                cachedAt: Value(DateTime.now().millisecondsSinceEpoch),
              ))
          .toList();
      await _dao.clearAndInsertAll(companions);
    } catch (e) {
      throw DatabaseException(message: 'Error al guardar caché: $e');
    }
  }

  @override
  Stream<List<ProductModel>> watchCachedProducts() {
    return _dao
        .watchAllProducts()
        .map((items) => items.map<ProductModel>(_toModel).toList());
  }

  // ── Helper ────────────────────────────────────────────────────────────────
  static ProductModel _toModel(Product p) => ProductModel(
        id: p.id,
        name: p.name,
        description: p.description,
        price: p.price,
        category: p.category,
        imageUrl: p.imageUrl,
        stock: p.stock,
        artisan: p.artisan,
        origin: p.origin,
      );
}
