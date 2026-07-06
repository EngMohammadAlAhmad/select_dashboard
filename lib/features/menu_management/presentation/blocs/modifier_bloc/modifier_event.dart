part of 'modifier_bloc.dart';

sealed class ModifierEvent extends Equatable {
  const ModifierEvent();
}

class GetModifiersGroupsEvent extends ModifierEvent {
  final int restaurantId;
  final int pageNumber;

  const GetModifiersGroupsEvent({
    required this.restaurantId,
    required this.pageNumber,
  });

  @override
  List<Object?> get props => [restaurantId, pageNumber];

}

class GetModifiersByGroupEvent extends ModifierEvent {
  final int groupId;
  //final int pageNumber;

  const GetModifiersByGroupEvent({
    required this.groupId,
    //required this.pageNumber,
  });

  @override
  List<Object?> get props => [groupId/*, pageNumber*/];

}

class UpdateModifierStatusEvent extends ModifierEvent {
  final int id;
  final bool isActive;

  const UpdateModifierStatusEvent({
    required this.id,
    required this.isActive,
  });

  @override
  List<Object?> get props => [id, isActive];
}

class DeleteModifiersGroupEvent extends ModifierEvent {
  final int groupId;
  final int restaurantId;

  const DeleteModifiersGroupEvent({
    required this.groupId,
    required this.restaurantId,
  });

  @override
  List<Object?> get props => [groupId, restaurantId];
}

class AddModifierEvent extends ModifierEvent {
  final AddModifierParams params;

  const AddModifierEvent({
    required this.params,
  });

  @override
  List<Object?> get props => [params];
}

class AddModifiersGroupEvent extends ModifierEvent {
  final AddModifiersGroupParams params;

  const AddModifiersGroupEvent({
    required this.params,
  });

  @override
  List<Object?> get props => [params];
}