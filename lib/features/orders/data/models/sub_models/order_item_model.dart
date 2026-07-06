import 'package:select_dashboard/features/orders/data/models/sub_models/component_model.dart';
import 'package:select_dashboard/features/orders/data/models/sub_models/modifier_brief_model.dart';
import 'package:select_dashboard/features/orders/domain/entities/sub_entities/order_item_entity.dart';

class OrderItemModel extends OrderItemEntity {
  const OrderItemModel({
    required super.id,
    required super.type,
    required super.referenceId,
    required super.price,
    required super.quantity,
    required super.totalPrice,
    required super.name,
    required super.modifiers,
    required super.components,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] ?? 0,
      type: json['type'] ?? '',
      referenceId: json['reference_id'] ?? 0,
      price: json['price'] ?? '',
      quantity: json['quantity'] ?? 0,
      totalPrice: json['total_price'] ?? '',
      name: json['name'] ?? '',

      modifiers: (json['modifiers'] as List? ?? [])
          .map((e) => ModifierBriefModel.fromJson(e))
          .toList(),

      components: (json['components'] as List? ?? [])
          .map((e) => ComponentModel.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'reference_id': referenceId,
      'price': price,
      'quantity': quantity,
      'total_price': totalPrice,
      'name': name,
      'modifiers': modifiers.map((e) => (e as ModifierBriefModel).toJson()).toList(),
      'components': components.map((e) => (e as ComponentModel).toJson()).toList(),
    };
  }
}