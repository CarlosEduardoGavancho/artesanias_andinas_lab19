// ============================================================================
//  features/orders/presentation/pages/orders_page.dart
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/providers/firebase_providers.dart';
import '../../domain/entities/order_entity.dart';
import '../controllers/order_controller.dart';

class OrdersPage extends ConsumerWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final uid = authState.valueOrNull?.uid;

    if (uid == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mis Pedidos')),
        body: const Center(
          child: Text('Debes iniciar sesión para ver tus pedidos'),
        ),
      );
    }

    final ordersAsync = ref.watch(ordersProvider(uid));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Pedidos'),
        centerTitle: true,
      ),
      body: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (orders) {
          if (orders.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_bag_outlined,
                      size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No tienes pedidos todavía',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (_, i) => _OrderCard(order: orders[i]),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderEntity order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final dateStr =
        DateFormat('dd/MM/yyyy HH:mm').format(order.createdAt);
    final statusColor = switch (order.status) {
      OrderStatus.completed => Colors.green,
      OrderStatus.cancelled => Colors.red,
      _ => Colors.orange,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    order.productName,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    order.status.name,
                    style: TextStyle(color: statusColor, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('Cantidad: ${order.quantity}',
                    style: const TextStyle(color: Colors.grey)),
                const Spacer(),
                Text(
                  'S/ ${order.total.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Color(0xFF8B4513)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(dateStr,
                    style:
                        const TextStyle(fontSize: 12, color: Colors.grey)),
                const Spacer(),
                if (!order.isSynced)
                  const Row(
                    children: [
                      Icon(Icons.cloud_off, size: 14, color: Colors.orange),
                      SizedBox(width: 4),
                      Text('Pendiente de sync',
                          style:
                              TextStyle(fontSize: 11, color: Colors.orange)),
                    ],
                  )
                else
                  const Row(
                    children: [
                      Icon(Icons.cloud_done, size: 14, color: Colors.green),
                      SizedBox(width: 4),
                      Text('Sincronizado',
                          style:
                              TextStyle(fontSize: 11, color: Colors.green)),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
