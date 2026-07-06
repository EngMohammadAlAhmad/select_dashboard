part of 'combo_bloc.dart';

sealed class ComboEvent extends Equatable {
  const ComboEvent();
}

class GetAllCombosEvent extends ComboEvent {
  final int restaurantId;
  final int pageNumber;

  const GetAllCombosEvent({
    required this.restaurantId,
    required this.pageNumber,
  });

  @override
  List<Object?> get props => [restaurantId, pageNumber];

}

class CreateComboEvent extends ComboEvent {
  final CreateAndUpdateComboParams params;

  const CreateComboEvent({
    required this.params,
  });

  @override
  List<Object?> get props => [params];

}

class ToggleComboStatusEvent extends ComboEvent {
  final int comboId;
  final bool isActive;
  final int restaurantId;
  final int pageNumber;

  const ToggleComboStatusEvent({
    required this.comboId,
    required this.isActive,
    required this.restaurantId,
    required this.pageNumber,
  });

  @override
  List<Object> get props => [comboId, isActive, restaurantId, pageNumber];
}

class DeleteComboEvent extends ComboEvent {
  final int comboId;
  final int restaurantId;
  final int pageNumber;

  const DeleteComboEvent({
    required this.comboId,
    required this.restaurantId,
    required this.pageNumber,
  });

  @override
  List<Object> get props => [comboId, restaurantId, pageNumber];
}

class UpdateComboEvent extends ComboEvent {
  final CreateAndUpdateComboParams params;

  const UpdateComboEvent({
    required this.params,
  });

  @override
  List<Object?> get props => [params];

}
