// ============================================================================
//  features/orders/presentation/controllers/order_controller.dart
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection_container.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/usecases/create_order_usecase.dart';
import '../../domain/usecases/get_orders_usecase.dart';

// Stream de órdenes del usuario actual
final ordersProvider =
    StreamProvider.family<List<OrderEntity>, String>((ref, buyerId) {
  final useCase = sl<GetOrdersUseCase>();
  return useCase(buyerId);
});

// Controlador para crear órdenes
final createOrderProvider =
    AsyncNotifierProvider<CreateOrderController, void>(
        CreateOrderController.new);

class CreateOrderController extends AsyncNotifier<void> {
  late CreateOrderUseCase _createOrder;

  @override
  Future<void> build() async {
    _createOrder = sl<CreateOrderUseCase>();
  }

  Future<String?> createOrder(CreateOrderParams params) async {
    state = const AsyncValue.loading();
    final result = await _createOrder(params);
    return result.fold(
      (failure) {
        state = const AsyncValue.data(null);
        return failure.message;
      },
      (order) {
        state = const AsyncValue.data(null);
        return null;
      },
    );
  }
}
