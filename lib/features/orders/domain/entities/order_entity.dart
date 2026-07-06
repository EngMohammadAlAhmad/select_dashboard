import 'package:equatable/equatable.dart';
import 'package:select_dashboard/features/orders/domain/entities/sub_entities/order_item_entity.dart';
import 'package:select_dashboard/features/orders/domain/entities/sub_entities/tax_entity.dart';
import 'package:select_dashboard/features/tables/domain/entities/table_entity.dart';

class OrderEntity extends Equatable {
  final int id;
  final int restaurantId;
  final int tableId;
  final String totalAmount;
  final String status;
  final String submittedAt;
  final String createdAt;
  final bool isPaid;
  final String? paymentMethod;

  final TableEntity table;

  final List<OrderItemEntity> orderItems;
  final List<TaxEntity> taxes;

  const OrderEntity({
    required this.id,
    required this.restaurantId,
    required this.tableId,
    required this.totalAmount,
    required this.status,
    required this.submittedAt,
    required this.createdAt,
    required this.isPaid,
    required this.paymentMethod,
    required this.table,
    required this.orderItems,
    required this.taxes,
  });

  @override
  List<Object?> get props => [
    id,
    restaurantId,
    tableId,
    totalAmount,
    status,
    submittedAt,
    createdAt,
    table,
    orderItems,
    taxes,
  ];
}