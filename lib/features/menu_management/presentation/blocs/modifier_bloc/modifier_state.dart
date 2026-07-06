part of 'modifier_bloc.dart';

abstract class ModifierState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ModifiersInitial extends ModifierState {}

// Wrapper for groups state
class ModifiersGroupsState extends ModifierState {
  final BaseState<List<ModifierGroupEntity>> state;

  ModifiersGroupsState(this.state);

  @override
  List<Object?> get props => [state];

  // Convenience getters
  bool get isLoading => state.isLoading;
  bool get isSuccess => state.isSuccess;
  bool get isError => state.isError;
  String get errorMessage => state.errorMessage;
  List<ModifierGroupEntity>? get groups => state.data;
  bool get hasReachedMax => state.hasReachedMax ?? false;
}

// Wrapper for options state
class ModifiersOptionsState extends ModifierState {
  final int groupId;
  final BaseState<List<ModifierEntity>> state;

  ModifiersOptionsState({
    required this.groupId,
    required this.state,
  });

  @override
  List<Object?> get props => [groupId, state];

  bool get isLoading => state.isLoading;
  bool get isSuccess => state.isSuccess;
  bool get isError => state.isError;
  String get errorMessage => state.errorMessage;
  List<ModifierEntity>? get options => state.data;
}

class ModifiersStatusUpdatedState extends ModifierState {
  final int optionId;
  final bool isActive;
  final BaseState<ModifierModel> state;

  ModifiersStatusUpdatedState({
    required this.optionId,
    required this.isActive,
    required this.state,
  });

  @override
  List<Object?> get props => [optionId, isActive, state];

  bool get isLoading => state.isLoading;
  bool get isSuccess => state.isSuccess;
  bool get isError => state.isError;
  String get errorMessage => state.errorMessage;
  ModifierModel? get updatedModifier => state.data;
}

class ModifierGroupDeletedState extends ModifierState {
  final int groupId;
  final BaseState<bool> state;

  ModifierGroupDeletedState({
    required this.groupId,
    required this.state,
  });

  @override
  List<Object?> get props => [groupId, state];

  bool get isLoading => state.isLoading;
  bool get isSuccess => state.isSuccess;
  bool get isError => state.isError;
  String get errorMessage => state.errorMessage;
}

class ModifierAddedState extends ModifierState {
  final int groupId;
  final BaseState<bool> state;

  ModifierAddedState({
    required this.groupId,
    required this.state,
  });

  @override
  List<Object?> get props => [groupId, state];

  bool get isLoading => state.isLoading;
  bool get isSuccess => state.isSuccess;
  bool get isError => state.isError;
  String get errorMessage => state.errorMessage;
}

class ModifiersGroupAddedState extends ModifierState {
  final BaseState<bool> state;

  ModifiersGroupAddedState({
    required this.state,
  });

  @override
  List<Object?> get props => [state];

  bool get isLoading => state.isLoading;
  bool get isSuccess => state.isSuccess;
  bool get isError => state.isError;
  String get errorMessage => state.errorMessage;
}