import 'package:select_dashboard/features/orders/data/models/sub_models/order_item_model.dart';
import 'package:select_dashboard/features/orders/data/models/sub_models/tax_model.dart';
import 'package:select_dashboard/features/orders/domain/entities/order_entity.dart';
import 'package:select_dashboard/features/tables/data/models/table_model.dart';

class OrderModel extends OrderEntity {
  const OrderModel({
    required super.id,
    required super.restaurantId,
    required super.tableId,
    required super.totalAmount,
    required super.status,
    required super.submittedAt,
    required super.createdAt,
    required super.isPaid,
    required super.paymentMethod,
    required super.table,
    required super.orderItems,
    required super.taxes,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] ?? 0,
      restaurantId: json['restaurant_id'] ?? 0,
      tableId: json['table_id'] ?? 0,
      totalAmount: json['total_amount'] ?? '',
      status: json['status'] ?? '',
      submittedAt: json['submitted_at'] ?? '',
      createdAt: json['created_at'] ?? '',
      isPaid: json['is_paid'] ?? false,
      paymentMethod: json['payment_method'] ?? '',

      table: TableModel.fromJson(json['table'] ?? {}),

      orderItems: (json['order_items'] as List? ?? [])
          .map((e) => OrderItemModel.fromJson(e))
          .toList(),

      taxes: (json['taxes'] as List? ?? [])
          .map((e) => TaxModel.fromJson(e))
          .toList(),
    );
  }
}