import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/orders/get_orders_params.dart';
import 'package:select_dashboard/core/params/orders/update_order_status_params.dart';
import 'package:select_dashboard/core/utils/handle_repository_call.dart';
import 'package:select_dashboard/features/orders/data/datasources/orders_remote_datasource.dart';
import 'package:select_dashboard/features/orders/domain/entities/order_entity.dart';
import 'package:select_dashboard/features/orders/domain/repositories/orders_repository.dart';

class OrdersRepositoryImpl extends OrdersRepository {
  final OrdersRemoteDatasource ordersRemoteDatasource;

  OrdersRepositoryImpl({required this.ordersRemoteDatasource});

  @override
  Future<Either<Failure, List<OrderEntity>>> getAllOrders({required GetAllOrdersParams params}) async {
    return handleRepositoryCall(() => ordersRemoteDatasource.getAllOrders(params: params));
  }

  @override
  Future<Either<Failure, dynamic>> updateOrderStatus({required UpdateOrderStatusParams params}) async {
    return handleRepositoryCall(() => ordersRemoteDatasource.updateOrderStatus(params: params));
  }
}