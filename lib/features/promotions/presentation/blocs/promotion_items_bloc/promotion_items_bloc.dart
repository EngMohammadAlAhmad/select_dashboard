import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:select_dashboard/core/enums/request_state.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/features/promotions/domain/usecases/get_promotion_items_use_case.dart';

part 'promotion_items_event.dart';

class PromotionItemsBloc extends Bloc<PromotionItemsEvent, BaseState<dynamic>> {
  final GetPromotionItemsUseCase getPromotionItemsUseCase;

  PromotionItemsBloc({
    required this.getPromotionItemsUseCase,
  }) : super(BaseState<dynamic>()) {
    on<GetPromotionItemsEvent>(_onGetPromotionItems);
  }

  Future<void> _onGetPromotionItems(
      GetPromotionItemsEvent event,
      Emitter<BaseState<dynamic>> emit) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    final failureOrSuccess = await getPromotionItemsUseCase.call(
      promotionId: event.promotionId,
    );

    failureOrSuccess.fold(
          (left) => emit(state.copyWith(
        requestStatus: RequestStatus.error,
        message: left.errMessage,
      )),
          (right) {
        emit(state.copyWith(
          requestStatus: RequestStatus.success,
          data: right,
        ));
      },
    );
  }
}