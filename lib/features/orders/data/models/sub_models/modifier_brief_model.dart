import 'package:select_dashboard/features/orders/domain/entities/sub_entities/modifier_brief_entity.dart';

class ModifierBriefModel extends ModifierBriefEntity {
  const ModifierBriefModel({
    required super.id,
    required super.groupId,
    required super.optionId,
    required super.name,
    required super.price,
    required super.quantity,
  });

  factory ModifierBriefModel.fromJson(Map<String, dynamic> json) {
    return ModifierBriefModel(
      id: json['id'] ?? 0,
      groupId: json['group_id'] ?? 0,
      optionId: json['option_id'] ?? 0,
      name: json['name'] ?? '',
      price: json['price'] ?? '',
      quantity: json['quantity'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'group_id': groupId,
      'option_id': optionId,
      'name': name,
      'price': price,
      'quantity': quantity,
    };
  }
}