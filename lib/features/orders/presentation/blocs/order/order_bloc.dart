import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:select_dashboard/core/enums/request_state.dart';
import 'package:select_dashboard/core/params/orders/get_orders_params.dart';
import 'package:select_dashboard/core/params/orders/update_order_status_params.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/features/orders/domain/entities/order_entity.dart';
import 'package:select_dashboard/features/orders/domain/usecases/get_all_orders_use_case.dart';
import 'package:select_dashboard/features/orders/domain/usecases/update_order_status_use_case.dart';

part 'order_event.dart';

class OrderBloc extends Bloc<OrderEvent, BaseState<List<OrderEntity>>> {
  final GetAllOrdersUseCase getAllOrdersUseCase;
  final UpdateOrderStatusUseCase updateOrderStatusUseCase;

  OrderBloc({
    required this.getAllOrdersUseCase,
    required this.updateOrderStatusUseCase,
  }) : super(BaseState<List<OrderEntity>>()) {
    on<GetAllOrdersEvent>(_onGetAllOrders);
    on<UpdateOrderStatusEvent>(_onUpdateOrderStatus);
  }

  Future<void> _onGetAllOrders(GetAllOrdersEvent event, Emitter<BaseState<List<OrderEntity>>> emit) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    final failureOrSuccess = await getAllOrdersUseCase.call(params: event.params);
    failureOrSuccess.fold(
          (left) => emit(state.copyWith(
            requestStatus: RequestStatus.error,
            message: left.errMessage,
            data: [], // Importaaaaaaaaaaaaant (to re-set the filters counters in the List viewing
          )),
          (right) => emit(state.success(right)),
    );
  }

  Future<void> _onUpdateOrderStatus(UpdateOrderStatusEvent event, Emitter<BaseState<List<OrderEntity>>> emit) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    final failureOrSuccess = await updateOrderStatusUseCase.call(params: event.params);
    failureOrSuccess.fold(
          (left) => emit(state.copyWith(
        requestStatus: RequestStatus.error,
        message: left.errMessage,
      )),
          (right) {
        final params = GetAllOrdersParams(
          restaurantId: event.params.restaurantId,
          sortDirection: event.params.sortDirection,
        );
        add(GetAllOrdersEvent(params: params));
      },
    );
  }
}
