import 'package:equatable/equatable.dart';
import 'package:select_dashboard/features/orders/domain/entities/sub_entities/component_entity.dart';
import 'package:select_dashboard/features/orders/domain/entities/sub_entities/modifier_brief_entity.dart';

class OrderItemEntity extends Equatable {
  final int id;
  final String type;
  final int referenceId;
  final String price;
  final int quantity;
  final String totalPrice;
  final String name;

  final List<ModifierBriefEntity> modifiers;
  final List<ComponentEntity> components;

  const OrderItemEntity({
    required this.id,
    required this.type,
    required this.referenceId,
    required this.price,
    required this.quantity,
    required this.totalPrice,
    required this.name,
    required this.modifiers,
    required this.components,
  });

  @override
  List<Object?> get props => [
    id,
    type,
    referenceId,
    price,
    quantity,
    totalPrice,
    name,
    modifiers,
    components,
  ];
}