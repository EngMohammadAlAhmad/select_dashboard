part of 'order_bloc.dart';

sealed class OrderEvent extends Equatable {
  const OrderEvent();
}

class GetAllOrdersEvent extends OrderEvent {
  final GetAllOrdersParams params;

  const GetAllOrdersEvent({required this.params});

  @override
  List<Object?> get props => [params];
}

class UpdateOrderStatusEvent extends OrderEvent {
  final UpdateOrderStatusParams params;

  const UpdateOrderStatusEvent({required this.params});

  @override
  List<Object?> get props => [params];
}
