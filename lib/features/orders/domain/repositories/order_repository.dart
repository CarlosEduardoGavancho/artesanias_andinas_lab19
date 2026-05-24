// ============================================================================
//  features/orders/domain/repositories/order_repository.dart
// ============================================================================

import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/order_entity.dart';

abstract class OrderRepository {
  Future<Either<Failure, OrderEntity>> createOrder({
    required String buyerId,
    required String artisanId,
    required int productId,
    required String productName,
    required double price,
    required int quantity,
  });

  Stream<List<OrderEntity>> watchOrders(String buyerId);
}
