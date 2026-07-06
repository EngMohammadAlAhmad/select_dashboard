import 'package:select_dashboard/features/orders/domain/entities/sub_entities/component_entity.dart';

class ComponentModel extends ComponentEntity {
  const ComponentModel({
    required super.id,
    required super.itemId,
    required super.quantity,
    required super.name,
  });

  factory ComponentModel.fromJson(Map<String, dynamic> json) {
    return ComponentModel(
      id: json['id'] ?? 0,
      itemId: json['item_id'] ?? 0,
      quantity: json['quantity'] ?? 0,
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'item_id': itemId,
      'quantity': quantity,
      'name': name,
    };
  }
}