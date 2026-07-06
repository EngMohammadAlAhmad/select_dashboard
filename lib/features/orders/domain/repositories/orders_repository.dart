import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/orders/get_orders_params.dart';
import 'package:select_dashboard/core/params/orders/update_order_status_params.dart';
import 'package:select_dashboard/features/orders/domain/entities/order_entity.dart';

abstract class OrdersRepository {

  Future<Either<Failure, List<OrderEntity>>> getAllOrders({required GetAllOrdersParams params});
  Future<Either<Failure, dynamic>> updateOrderStatus({required UpdateOrderStatusParams params});

}
