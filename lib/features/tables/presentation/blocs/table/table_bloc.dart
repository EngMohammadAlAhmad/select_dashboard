import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:select_dashboard/core/enums/request_state.dart';
import 'package:select_dashboard/core/params/tables/add_reservation_params.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/features/tables/domain/entities/table_entity.dart';
import 'package:select_dashboard/features/tables/domain/entities/tables_result_entity.dart';
import 'package:select_dashboard/features/tables/domain/usecases/add_reservation_use_case.dart';
import 'package:select_dashboard/features/tables/domain/usecases/add_table_use_case.dart';
import 'package:select_dashboard/features/tables/domain/usecases/delete_table_use_case.dart';
import 'package:select_dashboard/features/tables/domain/usecases/get_tables_by_restaurant_use_case.dart';
import 'package:select_dashboard/features/tables/domain/usecases/toggle_table_status_use_case.dart';

part 'table_event.dart';

class TablesBloc extends Bloc<TableEvent, BaseState<TablesResultEntity>> {
  final GetTablesByRestaurantUseCase getTablesByRestaurantUseCase;
  final AddTableUseCase addTableUseCase;
  final DeleteTableUseCase deleteTableUseCase;
  final ToggleTableStatusUseCase toggleTableStatusUseCase;
  final AddReservationUseCase addReservationUseCase;

  int _pageNumber = 1;

  TablesBloc({
    required this.getTablesByRestaurantUseCase,
    required this.addTableUseCase,
    required this.deleteTableUseCase,
    required this.toggleTableStatusUseCase,
    required this.addReservationUseCase,
  }) : super(BaseState<TablesResultEntity>()) {
    on<GetTablesByRestaurantEvent>(_onGetTablesByRestaurant);
    on<AddTableEvent>(_onAddTable);
    on<DeleteTableEvent>(_onDeleteTable);
    on<ToggleTableStatusEvent>(_onToggleTableStatus);
    on<AddReservationEvent>(_onAddReservation);
  }

  Future<void> _onGetTablesByRestaurant(GetTablesByRestaurantEvent event, Emitter<BaseState<TablesResultEntity>> emit) async {
    if (event.pageNumber == 1) {
      _pageNumber = 1;

      await _executeGetUseCase(
        getTablesByRestaurantUseCase.call(
          restaurantId: event.restaurantId,
          sectionId: event.sectionId,
          status: event.status,
          pageNumber: _pageNumber,
        ),
        emit,
        onSuccess: (right) {
          emit(state.copyWith(
            requestStatus: RequestStatus.success,
            hasReachedMax: right.tables.isEmpty || right.tables.length < 10,
            data: right,
          ));
        },
      );
    } else {
      final nextPage = _pageNumber + 1;

      await _executeGetUseCase(
        getTablesByRestaurantUseCase.call(
          restaurantId: event.restaurantId,
          sectionId: event.sectionId,
          status: event.status,
          pageNumber: nextPage,
        ),
        emit,
        onSuccess: (right) {
          if (right.tables.isEmpty || right.tables.length < 10) {
            // No more data or partial page
            if (right.tables.isEmpty) {
              // Truly no more data
              emit(state.copyWith(
                requestStatus: RequestStatus.success,
                hasReachedMax: true,
              ));
            } else {
              // Partial page - add it and mark as max
              _pageNumber = nextPage;
              emit(state.copyWith(
                requestStatus: RequestStatus.success,
                hasReachedMax: true,
                data: TablesResultEntity(
                  tables: List.of(state.data!.tables)..addAll(right.tables),
                  statusCounts: right.statusCounts,
                ),
              ));
            }
          } else {
            // Full page received, more might exist
            _pageNumber = nextPage;
            emit(state.copyWith(
              requestStatus: RequestStatus.success,
              hasReachedMax: false,
              data: TablesResultEntity(
                tables: List.of(state.data!.tables)..addAll(right.tables),
                statusCounts: right.statusCounts,
              ),
            ));
          }
        },
      );
    }
  }

  Future<void> _onAddTable(AddTableEvent event, Emitter<BaseState<TablesResultEntity>> emit) async {
    await _executeMutation(
      addTableUseCase.call(table: event.tableEntity),
      emit,
      emitLoading: false, // Preserves original behavior: AddTable did not emit loading
      onSuccess: (data) {
        _pageNumber = 1;
        add(GetTablesByRestaurantEvent(
          restaurantId: event.tableEntity.restaurantId,
          sectionId: event.sectionId,
          status: event.status,
          pageNumber: 1,
        ));
      },
    );
  }

  Future<void> _onDeleteTable(DeleteTableEvent event, Emitter<BaseState<TablesResultEntity>> emit) async {
    await _executeMutation(
      deleteTableUseCase.call(tableId: event.tableId),
      emit,
      onSuccess: (right) {
        emit(state.success(state.data!, message: right['message']));
        _pageNumber = 1;
        add(GetTablesByRestaurantEvent(
          restaurantId: event.restaurantId,
          sectionId: event.sectionId,
          status: event.status,
          pageNumber: 1,
        ));
      },
    );
  }

  Future<void> _onToggleTableStatus(ToggleTableStatusEvent event, Emitter<BaseState<TablesResultEntity>> emit) async {
    await _executeMutation(
      toggleTableStatusUseCase.call(tableId: event.tableId, isActive: event.isActive),
      emit,
      onSuccess: (right) {
        emit(state.success(state.data!, message: right['message']));
        _pageNumber = 1;
        add(GetTablesByRestaurantEvent(
          restaurantId: event.restaurantId,
          sectionId: event.sectionId,
          status: event.status,
          pageNumber: 1,
        ));
      },
    );
  }

  Future<void> _onAddReservation(AddReservationEvent event, Emitter<BaseState<TablesResultEntity>> emit) async {
    await _executeMutation(
      addReservationUseCase.call(params: event.params),
      emit,
      onSuccess: (right) {
        emit(state.success(state.data!, message: right['message']));
        _pageNumber = 1;
        add(GetTablesByRestaurantEvent(
          restaurantId: event.params.restaurantId,
          sectionId: event.params.sectionId,
          //status: event.params.status,
          pageNumber: 1,
        ));
      },
    );
  }

  // ==================== SHARED EXECUTION MECHANISMS ====================
  // Separated into two helpers to strictly preserve the difference between
  // `copyWith` (for pagination data preservation) and `state.loading()` (for mutations).

  /// Helper for GET events. Uses `copyWith` to ensure existing list data is NOT wiped during pagination.
  Future<void> _executeGetUseCase(
      Future<dynamic> useCaseFuture,
      Emitter<BaseState<TablesResultEntity>> emit, {
        required void Function(dynamic right) onSuccess,
      }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    final result = await useCaseFuture;

    result.fold(
          (left) => emit(state.copyWith(
        requestStatus: RequestStatus.error,
        message: left.errMessage,
      )),
          (right) => onSuccess(right),
    );
  }

  /// Helper for MUTATION events (Add, Delete, Toggle). Uses `state.loading()` as per original logic.
  Future<void> _executeMutation(
      Future<dynamic> useCaseFuture,
      Emitter<BaseState<TablesResultEntity>> emit, {
        required void Function(dynamic right) onSuccess,
        bool emitLoading = true,
      }) async {
    if (emitLoading) {
      emit(state.loading());
    }
    final result = await useCaseFuture;

    result.fold(
          (left) => emit(state.error(left)),
          (right) => onSuccess(right),
    );
  }
}