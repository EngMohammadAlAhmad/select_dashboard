import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/orders/update_order_status_params.dart';
import 'package:select_dashboard/features/orders/domain/repositories/orders_repository.dart';

class UpdateOrderStatusUseCase {
  final OrdersRepository ordersRepository;

  UpdateOrderStatusUseCase({required this.ordersRepository});

  Future<Either<Failure, dynamic>> call({required UpdateOrderStatusParams params}) {
    return ordersRepository.updateOrderStatus(params: params);
  }

}