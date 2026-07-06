import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/orders/get_orders_params.dart';
import 'package:select_dashboard/features/orders/domain/entities/order_entity.dart';
import 'package:select_dashboard/features/orders/domain/repositories/orders_repository.dart';

class GetAllOrdersUseCase {
  final OrdersRepository ordersRepository;

  GetAllOrdersUseCase({required this.ordersRepository});

  Future<Either<Failure, List<OrderEntity>>> call({required GetAllOrdersParams params}) {
    return ordersRepository.getAllOrders(params: params);
  }

}