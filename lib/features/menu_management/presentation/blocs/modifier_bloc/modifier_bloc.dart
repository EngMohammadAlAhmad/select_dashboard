import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:select_dashboard/core/enums/request_state.dart';
import 'package:select_dashboard/core/params/menu_management/add_modifier_params.dart';
import 'package:select_dashboard/core/params/menu_management/add_modifiers_group_params.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/features/menu_management/data/models/modifiers/modifier_model.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/modifiers/modifier_entity.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/modifiers/modifier_group_entity.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/modifiers/add_modifier_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/modifiers/add_modifiers_group_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/modifiers/delete_modifiers_group_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/modifiers/get_modifiers_by_group_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/modifiers/get_modifiers_groups_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/modifiers/toggle_modifier_status_use_case.dart';

part 'modifier_event.dart';
part 'modifier_state.dart';

class ModifierBloc extends Bloc<ModifierEvent, ModifierState> {
  final GetModifiersGroupsUseCase getModifiersGroupsUseCase;
  final GeModifiersByGroupUseCase geModifiersByGroupUseCase;
  final ToggleModifierStatusUseCase toggleModifierStatusUseCase;
  final DeleteModifiersGroupUseCase deleteModifiersGroupUseCase;
  final AddModifierUseCase addModifierUseCase;
  final AddModifiersGroupUseCase addModifiersGroupUseCase;

  int _pageNumber = 1;
  BaseState<List<ModifierGroupEntity>> _currentGroupsState = BaseState<List<ModifierGroupEntity>>();

  ModifierBloc({
    required this.getModifiersGroupsUseCase,
    required this.geModifiersByGroupUseCase,
    required this.toggleModifierStatusUseCase,
    required this.deleteModifiersGroupUseCase,
    required this.addModifierUseCase,
    required this.addModifiersGroupUseCase,
  }) : super(ModifiersInitial()) {
    on<GetModifiersGroupsEvent>(_onGetModifiersGroups);
    on<GetModifiersByGroupEvent>(_onGetModifiersByGroup);
    on<UpdateModifierStatusEvent>(_onUpdateModifierStatus);
    on<DeleteModifiersGroupEvent>(_onDeleteModifiersGroup);
    on<AddModifierEvent>(_onAddModifier);
    on<AddModifiersGroupEvent>(_onAddModifiersGroup);
  }

  // ==================== EVENT HANDLERS ====================

  Future<void> _onGetModifiersGroups(
      GetModifiersGroupsEvent event,
      Emitter<ModifierState> emit,
      ) async {
    if (event.pageNumber == 1) {
      await _fetchFirstGroupsPage(event, emit);
    } else {
      await _fetchNextGroupsPage(event, emit);
    }
  }

  Future<void> _onGetModifiersByGroup(
      GetModifiersByGroupEvent event,
      Emitter<ModifierState> emit,
      ) async {
    ModifierState wrap(BaseState<List<ModifierEntity>> state) =>
        ModifiersOptionsState(groupId: event.groupId, state: state);

    final loadingState = _emitLoading(emit, BaseState<List<ModifierEntity>>(), wrap);

    final failureOrSuccess = await geModifiersByGroupUseCase.call(
      groupId: event.groupId,
    );

    failureOrSuccess.fold(
          (left) {
        _emitError(emit, loadingState, left, wrap);
      },
          (right) {
        _emitSuccess(emit, loadingState, right, wrap);
      },
    );
  }

  Future<void> _onUpdateModifierStatus(
      UpdateModifierStatusEvent event,
      Emitter<ModifierState> emit,
      ) async {
    ModifierState wrap(BaseState<ModifierModel> state) => ModifiersStatusUpdatedState(
      optionId: event.id,
      isActive: event.isActive,
      state: state,
    );

    final loadingState = _emitLoading(emit, BaseState<ModifierModel>(), wrap);

    final failureOrSuccess = await toggleModifierStatusUseCase.call(
      modifierId: event.id,
      isActive: event.isActive,
    );

    failureOrSuccess.fold(
          (left) {
        _emitError(emit, loadingState, left, wrap);
      },
          (right) {
        // right should contain the updated ModifierModel from the API response
        _emitSuccess(
          emit,
          loadingState,
          right,
          wrap,
          message: 'Status updated successfully',
        );
      },
    );
  }

  Future<void> _onDeleteModifiersGroup(
      DeleteModifiersGroupEvent event,
      Emitter<ModifierState> emit,
      ) async {
    ModifierState wrap(BaseState<bool> state) =>
        ModifierGroupDeletedState(groupId: event.groupId, state: state);

    // First emit a loading state for the specific group being deleted.
    // NOTE: unlike AddModifierEvent/AddModifiersGroupEvent, this never threads
    // a state variable -- every transition below starts from a fresh
    // BaseState<bool>(), exactly as in the original.
    _emitLoading(emit, BaseState<bool>(), wrap);

    final failureOrSuccess = await deleteModifiersGroupUseCase.call(
      groupId: event.groupId,
    );

    failureOrSuccess.fold(
          (left) {
        // Emit error state
        _emitError(emit, BaseState<bool>(), left, wrap);

        // Also update the groups list state to reflect the error
        _markGroupsListAsErrored(emit);
      },
          (right) {
        // Emit success state for deletion
        _emitSuccess(
          emit,
          BaseState<bool>(),
          true,
          wrap,
          message: 'Modifier group deleted successfully',
        );

        // Update the local groups list by removing the deleted group
        _removeGroupFromLocalList(emit, event.groupId);

        // Also refetch groups to ensure consistency
        add(GetModifiersGroupsEvent(
          restaurantId: event.restaurantId,
          pageNumber: 1,
        ));
      },
    );
  }

  Future<void> _onAddModifier(
      AddModifierEvent event,
      Emitter<ModifierState> emit,
      ) async {
    ModifierState wrap(BaseState<bool> state) =>
        ModifierAddedState(groupId: event.params.groupId, state: state);

    final loadingState = _emitLoading(emit, BaseState<bool>(), wrap);

    final failureOrSuccess = await addModifierUseCase.call(
      params: AddModifierParams(
        groupId: event.params.groupId,
        restaurantId: event.params.restaurantId,
        nameAr: event.params.nameAr,
        nameEn: event.params.nameEn,
        price: event.params.price,
        isActive: event.params.isActive,
      ),
    );

    failureOrSuccess.fold(
          (left) {
        _emitError(emit, loadingState, left, wrap);
      },
          (right) {
        _emitSuccess(
          emit,
          loadingState,
          true,
          wrap,
          message: 'Modifier option added successfully',
        );
      },
    );
  }

  Future<void> _onAddModifiersGroup(
      AddModifiersGroupEvent event,
      Emitter<ModifierState> emit,
      ) async {
    ModifierState wrap(BaseState<bool> state) => ModifiersGroupAddedState(state: state);

    final loadingState = _emitLoading(emit, BaseState<bool>(), wrap);

    final failureOrSuccess = await addModifiersGroupUseCase.call(
      params: event.params,
    );

    failureOrSuccess.fold(
          (left) {
        _emitError(emit, loadingState, left, wrap);
      },
          (right) {
        _emitSuccess(
          emit,
          loadingState,
          true,
          wrap,
          message: 'Modifier group added successfully',
        );

        // Refetch groups
        add(GetModifiersGroupsEvent(
          restaurantId: event.params.restaurantId,
          pageNumber: 1,
        ));
      },
    );
  }

  // ==================== GetModifiersGroupsEvent PAGING ====================
  // Page 1 resets the list; later pages append to it -- the success logic
  // genuinely differs between the two, so they stay as separate methods.
  // The loading step also differs intentionally: page 1 calls .loading()
  // (matches _emitLoading), pagination uses .copyWith(requestStatus: loading)
  // so the already-fetched list stays visible while the next page loads --
  // that one is NOT routed through _emitLoading, to avoid wiping the list.

  Future<void> _fetchFirstGroupsPage(
      GetModifiersGroupsEvent event,
      Emitter<ModifierState> emit,
      ) async {
    _pageNumber = 1;

    _currentGroupsState = _emitLoading(emit, _currentGroupsState, _wrapGroupsState);

    final failureOrSuccess = await getModifiersGroupsUseCase.call(
      restaurantId: event.restaurantId,
      pageNumber: _pageNumber,
    );

    failureOrSuccess.fold(
          (left) {
        _currentGroupsState = _emitError(emit, _currentGroupsState, left, _wrapGroupsState);
      },
          (right) {
        _currentGroupsState = _currentGroupsState.success(right).copyWith(
          hasReachedMax: right.isEmpty || right.length < 10,
        );
        emit(_wrapGroupsState(_currentGroupsState));
      },
    );
  }

  Future<void> _fetchNextGroupsPage(
      GetModifiersGroupsEvent event,
      Emitter<ModifierState> emit,
      ) async {
    final nextPage = _pageNumber + 1;

    // Show loading while keeping existing data
    _currentGroupsState = _currentGroupsState.copyWith(
      requestStatus: RequestStatus.loading,
    );
    emit(_wrapGroupsState(_currentGroupsState));

    final failureOrSuccess = await getModifiersGroupsUseCase.call(
      restaurantId: event.restaurantId,
      pageNumber: nextPage,
    );

    failureOrSuccess.fold(
          (left) {
        _currentGroupsState = _emitError(emit, _currentGroupsState, left, _wrapGroupsState);
      },
          (right) {
        if (right.isEmpty) {
          _currentGroupsState = _currentGroupsState.copyWith(
            requestStatus: RequestStatus.success,
            hasReachedMax: true,
          );
        } else {
          _pageNumber = nextPage;
          final updatedList = List<ModifierGroupEntity>.from(_currentGroupsState.data ?? [])
            ..addAll(right);

          _currentGroupsState = _currentGroupsState.success(updatedList).copyWith(
            hasReachedMax: right.length < 10,
          );
        }
        emit(_wrapGroupsState(_currentGroupsState));
      },
    );
  }

  // ==================== _currentGroupsState SIDE-EFFECT HELPERS ====================
  // Used only by _onDeleteModifiersGroup; extracted for readability since
  // each is a conditional read-modify-emit on the persisted groups list.

  void _markGroupsListAsErrored(Emitter<ModifierState> emit) {
    if (_currentGroupsState.data != null) {
      _currentGroupsState = _currentGroupsState.copyWith(
        requestStatus: RequestStatus.error,
      );
      emit(_wrapGroupsState(_currentGroupsState));
    }
  }

  void _removeGroupFromLocalList(Emitter<ModifierState> emit, int groupId) {
    if (_currentGroupsState.data != null) {
      final updatedGroups = List<ModifierGroupEntity>.from(_currentGroupsState.data!)
          .where((group) => group.id != groupId)
          .toList();

      _currentGroupsState = _currentGroupsState.success(updatedGroups);
      emit(_wrapGroupsState(_currentGroupsState));
    }
  }

  ModifierState _wrapGroupsState(BaseState<List<ModifierGroupEntity>> state) =>
      ModifiersGroupsState(state);

  // ==================== SHARED STATE-TRANSITION MECHANISM ====================
  // Every handler above follows the same micro-pattern: move a BaseState<T>
  // into loading/error/success, wrap it in its event-specific ModifierState,
  // and emit. That's the repeated mechanism, factored out once. The caller
  // decides what "previous" state to transition from -- a threaded variable,
  // or a fresh BaseState<T>() -- so each handler's original threading
  // behavior (or lack of it) is fully preserved.

  // ==================== SHARED STATE-TRANSITION MECHANISM ====================
  // Every handler above follows the same micro-pattern: move a BaseState<T>
  // into loading/error/success, wrap it in its event-specific ModifierState,
  // and emit. That's the repeated mechanism, factored out once. The caller
  // decides what "previous" state to transition from -- a threaded variable,
  // or a fresh BaseState<T>() -- so each handler's original threading
  // behavior (or lack of it) is fully preserved.
  //
  // NOTE: `data` and `failure` are intentionally typed `dynamic`, not `T`.
  // Some use cases (e.g. toggleModifierStatusUseCase) return an Either whose
  // right-hand value isn't statically pinned to a concrete type, exactly as
  // in the original code (see the "should contain" comment below). Typing
  // these params as `T` would force Dart to infer T from a dynamic value
  // *and* from `previous`/`wrap` at the same time, which is what caused the
  // "Couldn't infer type parameter 'T'" error. Keeping them dynamic mirrors
  // exactly how the original `statusState.success(right, ...)` worked: a
  // dynamic value flowing into a method expecting T, checked at runtime.

  BaseState<T> _emitLoading<T>(
      Emitter<ModifierState> emit,
      BaseState<T> previous,
      ModifierState Function(BaseState<T> state) wrap,
      ) {
    final loadingState = previous.loading();
    emit(wrap(loadingState));
    return loadingState;
  }

  BaseState<T> _emitError<T>(
      Emitter<ModifierState> emit,
      BaseState<T> previous,
      dynamic failure,
      ModifierState Function(BaseState<T> state) wrap,
      ) {
    final errorState = previous.error(failure);
    emit(wrap(errorState));
    return errorState;
  }

  BaseState<T> _emitSuccess<T>(
      Emitter<ModifierState> emit,
      BaseState<T> previous,
      dynamic data,
      ModifierState Function(BaseState<T> state) wrap, {
        String? message,
      }) {
    final successState = previous.success(data, message: message);
    emit(wrap(successState));
    return successState;
  }

}