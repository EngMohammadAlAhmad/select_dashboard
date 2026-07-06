import 'package:equatable/equatable.dart';

class ModifierBriefEntity extends Equatable {
  final int id;
  final int groupId;
  final int optionId;
  final String name;
  final String price;
  final int quantity;

  const ModifierBriefEntity({
    required this.id,
    required this.groupId,
    required this.optionId,
    required this.name,
    required this.price,
    required this.quantity,
  });

  @override
  List<Object?> get props => [id, groupId, optionId, name, price, quantity];
}