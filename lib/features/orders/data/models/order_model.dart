// ============================================================================
//  features/orders/data/models/order_model.dart
// ============================================================================

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/order_entity.dart';

class OrderModel {
  final int id;
  final String? firestoreId;
  final String buyerId;
  final String artisanId;
  final int productId;
  final String productName;
  final double price;
  final int quantity;
  final String status;
  final int createdAt;
  final String syncStatus;

  const OrderModel({
    required this.id,
    this.firestoreId,
    required this.buyerId,
    required this.artisanId,
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.status,
    required this.createdAt,
    required this.syncStatus,
  });

  factory OrderModel.fromDrift(OrderItem item) => OrderModel(
        id: item.id,
        firestoreId: item.firestoreId,
        buyerId: item.buyerId,
        artisanId: item.artisanId,
        productId: item.productId,
        productName: item.productName,
        price: item.price,
        quantity: item.quantity,
        status: item.status,
        createdAt: item.createdAt,
        syncStatus: item.syncStatus,
      );

  OrderEntity toEntity() => OrderEntity(
        id: id,
        firestoreId: firestoreId,
        buyerId: buyerId,
        artisanId: artisanId,
        productId: productId,
        productName: productName,
        price: price,
        quantity: quantity,
        status: _mapStatus(status),
        createdAt: DateTime.fromMillisecondsSinceEpoch(createdAt),
        isSynced: syncStatus == 'synced',
      );

  OrdersCompanion toCompanion() => OrdersCompanion(
        buyerId: Value(buyerId),
        artisanId: Value(artisanId),
        productId: Value(productId),
        productName: Value(productName),
        price: Value(price),
        quantity: Value(quantity),
        status: Value(status),
        createdAt: Value(createdAt),
      );

  static OrderStatus _mapStatus(String status) {
    switch (status) {
      case 'completed':
        return OrderStatus.completed;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.pending;
    }
  }
}
