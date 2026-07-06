import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:select_dashboard/core/enums/request_state.dart';
import 'package:select_dashboard/core/params/menu_management/create_and_update_combo_params.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/combos/combo_entity.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/combos/create_combo_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/combos/delete_combo_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/combos/get_all_combos_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/combos/toggle_combo_status_use_case.dart';
import 'package:select_dashboard/features/menu_management/domain/usecases/combos/update_combo_use_case.dart';

part 'combo_event.dart';

class ComboBloc extends Bloc<ComboEvent, BaseState<dynamic>> {
  final GetAllCombosUseCase getAllCombosUseCase;
  final CreateComboUseCase createComboUseCase;
  final ToggleComboStatusUseCase toggleComboStatusUseCase;
  final DeleteComboUseCase deleteComboUseCase;
  final UpdateComboUseCase updateComboUseCase;

  ComboBloc({
    required this.getAllCombosUseCase,
    required this.createComboUseCase,
    required this.toggleComboStatusUseCase,
    required this.deleteComboUseCase,
    required this.updateComboUseCase,
  }) : super(const BaseState<dynamic>(currentPage: 1)) {
    on<GetAllCombosEvent>(_onGetAllCombos);
    on<CreateComboEvent>(_onCreateCombo);
    on<ToggleComboStatusEvent>(_onToggleComboStatus);
    on<DeleteComboEvent>(_onDeleteCombo);
    on<UpdateComboEvent>(_onUpdateCombo);
  }

  Future<void> _onGetAllCombos(GetAllCombosEvent event, Emitter<BaseState<dynamic>> emit) async {
    if (event.pageNumber == 1) {
      emit(state.copyWith(requestStatus: RequestStatus.loading));

      final result = await getAllCombosUseCase.call(
        restaurantId: event.restaurantId,
        pageNumber: 1,
      );

      result.fold(
            (failure) => emit(
          state.copyWith(
            requestStatus: RequestStatus.error,
            message: failure.errMessage,
          ),
        ),
            (combos) => emit(
          state.copyWith(
            requestStatus: RequestStatus.success,
            currentPage: event.pageNumber,
            hasReachedMax:
            combos.isEmpty || combos.length < 10,
            data: combos,
          ),
        ),
      );

      return;
    }

    final currentData = List<ComboEntity>.from(state.data ?? []);

    final result = await getAllCombosUseCase.call(
      restaurantId: event.restaurantId,
      pageNumber: event.pageNumber,
    );

    result.fold(
          (failure) => emit(
            state.copyWith(
              requestStatus: RequestStatus.error,
              message: failure.errMessage,
            ),
          ),
          (combos) {
            final updatedData = [
              ...currentData,
              ...combos,
            ];

            emit(
              state.copyWith(
                requestStatus: RequestStatus.success,
                currentPage: event.pageNumber,
                hasReachedMax:
                combos.isEmpty || combos.length < 10,
                data: updatedData,
              ),
            );
          },
    );
  }

  Future<void> _onCreateCombo(CreateComboEvent event, Emitter<BaseState<dynamic>> emit) async {
    await _executeRequest(
      emit, () => createComboUseCase.call(
        params: event.params,
      ),
      onSuccess: (response) async {
        emit(
          state.copyWith(
            requestStatus: RequestStatus.success,
            message: response['message'],
          ),
        );

        add(
          GetAllCombosEvent(
            restaurantId: event.params.restaurantId,
            pageNumber: 1,
          ),
        );
      },
    );
  }

  Future<void> _onToggleComboStatus(ToggleComboStatusEvent event, Emitter<BaseState<dynamic>> emit) async {
    await _executeRequest(
      emit, () => toggleComboStatusUseCase.call(
        comboId: event.comboId,
        isActive: event.isActive,
      ),
      onSuccess: (_) async {
        await _reloadCurrentPagination(
          emit,
          event.restaurantId,
        );
      },
    );
  }

  Future<void> _onDeleteCombo(DeleteComboEvent event, Emitter<BaseState<dynamic>> emit) async {
    await _executeRequest(
      emit, () => deleteComboUseCase.call(
        comboId: event.comboId,
      ),
      onSuccess: (_) async {
        await _reloadCurrentPagination(
          emit,
          event.restaurantId,
        );
      },
    );
  }

  Future<void> _onUpdateCombo(UpdateComboEvent event, Emitter<BaseState<dynamic>> emit) async {
    await _executeRequest(
      emit, () => updateComboUseCase.call(
        params: event.params,
      ),
      onSuccess: (response) async {
        emit(
          state.copyWith(
            message: response['message'],
          ),
        );

        await _reloadCurrentPagination(
          emit,
          event.params.restaurantId,
        );
      },
    );
  }

  // ==========================================================
  // Reload Current Pagination
  // Preserves pages from 1 -> currentPage
  // ==========================================================

  Future<void> _reloadCurrentPagination(Emitter<BaseState<dynamic>> emit, int restaurantId) async {
    final currentPage = state.currentPage;

    List<ComboEntity> allCombos = [];

    for (int page = 1; page <= currentPage; page++) {
      final result = await getAllCombosUseCase.call(
        restaurantId: restaurantId,
        pageNumber: page,
      );

      bool shouldStop = false;

      result.fold(
            (failure) {
              shouldStop = true;
              if (!emit.isDone) {
                emit(
                  state.copyWith(
                    requestStatus:
                    RequestStatus.error,
                    message: failure.errMessage,
                  ),
                );
              }
            },
            (combos) {
              allCombos.addAll(combos);
              if (combos.isEmpty || combos.length < 10) {
                shouldStop = true;
              }
            },
      );
      if (shouldStop) break;
    }

    if (!emit.isDone) {
      emit(
        state.copyWith(
          requestStatus: RequestStatus.success,
          currentPage: currentPage,
          data: allCombos,
          hasReachedMax:
          allCombos.length < 10,
        ),
      );
    }
  }

  Future<void> _executeRequest(
      Emitter<BaseState<dynamic>> emit,
      Future<Either<dynamic, dynamic>>
      Function() request, {
        required Future<void> Function(dynamic data) onSuccess,
      }) async {
    emit(
      state.copyWith(
        requestStatus: RequestStatus.loading,
      ),
    );

    final result = await request();

    await result.fold(
          (failure) async {
            if (!emit.isDone) {
              emit(
                state.copyWith(
                  requestStatus:
                  RequestStatus.error,
                  message: failure.errMessage,
                ),
              );
            }
          },
          (data) async {
            await onSuccess(data);
          },
    );
  }
}