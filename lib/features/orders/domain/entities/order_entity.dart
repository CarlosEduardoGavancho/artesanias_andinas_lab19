// ============================================================================
//  features/orders/domain/entities/order_entity.dart  (Actividad de Extensión)
// ============================================================================

import 'package:equatable/equatable.dart';

enum OrderStatus { pending, completed, cancelled }

class OrderEntity extends Equatable {
  final int id;
  final String? firestoreId;
  final String buyerId;
  final String artisanId;
  final int productId;
  final String productName;
  final double price;
  final int quantity;
  final OrderStatus status;
  final DateTime createdAt;
  final bool isSynced;

  const OrderEntity({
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
    required this.isSynced,
  });

  double get total => price * quantity;

  OrderEntity copyWith({
    int? id,
    String? firestoreId,
    String? buyerId,
    String? artisanId,
    int? productId,
    String? productName,
    double? price,
    int? quantity,
    OrderStatus? status,
    DateTime? createdAt,
    bool? isSynced,
  }) =>
      OrderEntity(
        id: id ?? this.id,
        firestoreId: firestoreId ?? this.firestoreId,
        buyerId: buyerId ?? this.buyerId,
        artisanId: artisanId ?? this.artisanId,
        productId: productId ?? this.productId,
        productName: productName ?? this.productName,
        price: price ?? this.price,
        quantity: quantity ?? this.quantity,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
        isSynced: isSynced ?? this.isSynced,
      );

  @override
  List<Object?> get props => [
        id,
        firestoreId,
        buyerId,
        artisanId,
        productId,
        productName,
        price,
        quantity,
        status,
        createdAt,
        isSynced,
      ];
}
