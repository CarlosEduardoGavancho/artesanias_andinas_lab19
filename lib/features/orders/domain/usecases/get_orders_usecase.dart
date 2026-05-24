// ============================================================================
//  features/orders/domain/usecases/get_orders_usecase.dart
// ============================================================================

import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

class GetOrdersUseCase {
  final OrderRepository repository;
  const GetOrdersUseCase({required this.repository});

  Stream<List<OrderEntity>> call(String buyerId) =>
      repository.watchOrders(buyerId);
}
