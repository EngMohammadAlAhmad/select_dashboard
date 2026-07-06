import 'package:equatable/equatable.dart';

class ComponentEntity extends Equatable {
  final int id;
  final int itemId;
  final int quantity;
  final String name;

  const ComponentEntity({
    required this.id,
    required this.itemId,
    required this.quantity,
    required this.name,
  });

  @override
  List<Object?> get props => [id, itemId, quantity, name];
}