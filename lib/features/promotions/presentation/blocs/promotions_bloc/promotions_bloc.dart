import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:select_dashboard/core/enums/request_state.dart';
import 'package:select_dashboard/core/params/promotions/add_promotion_params.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/features/promotions/domain/usecases/add_promotion_use_case.dart';
import 'package:select_dashboard/features/promotions/domain/usecases/delete_promotion_use_case.dart';
import 'package:select_dashboard/features/promotions/domain/usecases/get_promotions_ue_case.dart';
import 'package:select_dashboard/features/promotions/domain/usecases/toggle_promotion_status_use_case.dart';

part 'promotions_event.dart';

class PromotionsBloc extends Bloc<PromotionsEvent, BaseState<dynamic>> {
  final GetPromotionsUeCase getPromotionsUeCase;
  final TogglePromotionStatusUseCase togglePromotionStatusUseCase;
  final AddPromotionUseCase addPromotionUseCase;
  final DeletePromotionUseCase deletePromotionUseCase;

  int _pageNumber = 1;

  PromotionsBloc({
    required this.getPromotionsUeCase,
    required this.togglePromotionStatusUseCase,
    required this.addPromotionUseCase,
    required this.deletePromotionUseCase,
  }) : super(BaseState<dynamic>()) {
    on<GetPromotionsEvent>(_onGetPromotions);
    on<TogglePromotionStatusEvent>(_onTogglePromotionStatus);
    on<AddPromotionEvent>(_onAddPromotion);
    on<DeletePromotionEvent>(_onDeletePromotion);
  }

  Future<void> _onGetPromotions(GetPromotionsEvent event, Emitter<BaseState<dynamic>> emit) async {
    if (event.pageNumber == 1) {
      _pageNumber = 1;

      await _executeUseCase<List<dynamic>>(
        getPromotionsUeCase.call(restaurantId: event.restaurantId, pageNumber: _pageNumber),
        emit,
        onSuccess: (right) {
          _emitSuccess(
            emit,
            data: right,
            hasReachedMax: right.isEmpty || right.length < 10,
          );
        },
      );
    } else {
      final nextPage = _pageNumber + 1;

      await _executeUseCase<List<dynamic>>(
        getPromotionsUeCase.call(restaurantId: event.restaurantId, pageNumber: nextPage),
        emit,
        onSuccess: (right) {
          if (right.isEmpty || right.length < 10) {
            if (right.isEmpty) {
              _emitSuccess(emit, hasReachedMax: true);
            } else {
              _pageNumber = nextPage;
              _emitSuccess(
                emit,
                hasReachedMax: true,
                data: List.of(state.data!)..addAll(right),
              );
            }
          } else {
            _pageNumber = nextPage;
            _emitSuccess(
              emit,
              hasReachedMax: false,
              data: List.of(state.data!)..addAll(right),
            );
          }
        },
      );
    }
  }

  Future<void> _onTogglePromotionStatus(TogglePromotionStatusEvent event, Emitter<BaseState<dynamic>> emit) async {
    await _executeUseCase<dynamic>(
      togglePromotionStatusUseCase.call(
        promotionId: event.promotionId,
        isActive: event.isActive,
      ),
      emit,
      onSuccess: (right) {
        add(GetPromotionsEvent(
          restaurantId: event.restaurantId,
          pageNumber: _pageNumber,
        ));
      },
    );
  }

  Future<void> _onAddPromotion(AddPromotionEvent event, Emitter<BaseState<dynamic>> emit) async {
    await _executeUseCase<dynamic>(
      addPromotionUseCase.call(params: event.params),
      emit,
      onSuccess: (right) {
        add(GetPromotionsEvent(
          restaurantId: event.restaurantId,
          pageNumber: _pageNumber,
        ));
      },
    );
  }

  Future<void> _onDeletePromotion(DeletePromotionEvent event, Emitter<BaseState<dynamic>> emit) async {
    await _executeUseCase<dynamic>(
      deletePromotionUseCase.call(promotionId: event.promotionId),
      emit,
      onSuccess: (right) {
        add(GetPromotionsEvent(
          restaurantId: event.restaurantId,
          pageNumber: _pageNumber,
        ));
      },
    );
  }

  // ==================== SHARED STATE-TRANSITION & EXECUTION MECHANISM ====================
  // Extracted to avoid repeating `emit(state.copyWith(...))` and `fold` logic in every handler.
  // The logic remains exactly the same; this just centralizes the state updates and use case execution.

  /// Centralized helper to execute a use case, emit loading, and handle the Either fold.
  Future<void> _executeUseCase<T>(
      Future<dynamic> useCaseFuture,
      Emitter<BaseState<dynamic>> emit, {
        required void Function(T right) onSuccess,
      }) async {
    _emitLoading(emit);
    final result = await useCaseFuture;

    result.fold(
          (left) => _emitError(emit, left.errMessage),
          (right) => onSuccess(right as T),
    );
  }

  void _emitLoading(Emitter<BaseState<dynamic>> emit) {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
  }

  void _emitError(Emitter<BaseState<dynamic>> emit, String? message) {
    emit(state.copyWith(requestStatus: RequestStatus.error, message: message));
  }

  void _emitSuccess(Emitter<BaseState<dynamic>> emit, {dynamic data, bool? hasReachedMax}) {
    // Fallback to current state values if not explicitly provided to perfectly
    // mimic the original `copyWith` behavior without risking null overwrites.
    emit(state.copyWith(
      requestStatus: RequestStatus.success,
      data: data ?? state.data,
      hasReachedMax: hasReachedMax ?? state.hasReachedMax,
    ));
  }

}