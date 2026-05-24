// ============================================================================
//  features/orders/data/repositories/order_repository_impl.dart
//
//  Offline-First: Drift local → sync_queue → Firestore (SyncService)
// ============================================================================

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart' show Value;

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/orders_dao.dart';
import '../../../../core/database/daos/sync_queue_dao.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/sync/sync_service.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/repositories/order_repository.dart';
import '../models/order_model.dart';

class OrderRepositoryImpl implements OrderRepository {
  final OrdersDao ordersDao;
  final SyncQueueDao syncQueueDao;
  final Connectivity connectivity;
  final SyncService? syncService;

  const OrderRepositoryImpl({
    required this.ordersDao,
    required this.syncQueueDao,
    required this.connectivity,
    this.syncService,
  });

  Future<bool> _isOnline() async {
    final result = await connectivity.checkConnectivity();
    return !result.contains(ConnectivityResult.none) && result.isNotEmpty;
  }

  @override
  Future<Either<Failure, OrderEntity>> createOrder({
    required String buyerId,
    required String artisanId,
    required int productId,
    required String productName,
    required double price,
    required int quantity,
  }) async {
    try {
      final companion = OrdersCompanion(
        buyerId: Value(buyerId),
        artisanId: Value(artisanId),
        productId: Value(productId),
        productName: Value(productName),
        price: Value(price),
        quantity: Value(quantity),
        createdAt: Value(DateTime.now().millisecondsSinceEpoch),
      );

      // 1. Guardar en Drift (offline-first)
      final localId = await ordersDao.insertOrder(companion);

      // 2. Sincronizar o encolar
      if (await _isOnline()) {
        final item = await ordersDao.getById(localId);
        if (item != null) {
          syncService?.syncOrderToCloud(item);
        }
      } else {
        await syncQueueDao.enqueue(
          operation: 'INSERT',
          entityType: 'order',
          entityId: localId,
        );
      }

      final inserted = await ordersDao.getById(localId);
      if (inserted == null) {
        return const Left(DatabaseFailure(message: 'No se pudo recuperar la orden'));
      }
      return Right(OrderModel.fromDrift(inserted).toEntity());
    } catch (e) {
      return Left(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Stream<List<OrderEntity>> watchOrders(String buyerId) {
    return ordersDao
        .watchOrdersByBuyer(buyerId)
        .map((items) => items.map((i) => OrderModel.fromDrift(i).toEntity()).toList());
  }
}
