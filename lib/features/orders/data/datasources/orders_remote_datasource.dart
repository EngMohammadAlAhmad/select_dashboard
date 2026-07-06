import 'package:select_dashboard/core/databases/api/api_consumer.dart';
import 'package:select_dashboard/core/databases/api/end_points.dart';
import 'package:select_dashboard/core/databases/cache/cache_helper.dart';
import 'package:select_dashboard/core/params/orders/get_orders_params.dart';
import 'package:select_dashboard/core/params/orders/update_order_status_params.dart';
import 'package:select_dashboard/features/orders/data/models/order_model.dart';

class OrdersRemoteDatasource {
  final ApiConsumer api;
  final CacheHelper cacheHelper;

  OrdersRemoteDatasource({required this.api, required this.cacheHelper});

  Future<List<OrderModel>> getAllOrders({required GetAllOrdersParams params}) async {
    final String token = cacheHelper.getAuthToken();

    final Map<String, dynamic> body = {
      "restaurant_id": params.restaurantId,
      //"status": params.status,
      "sort_direction": params.sortDirection,
      "pageNumber": 1,
      "pageSize": 1000,
    };


    final response = await api.post(
      EndPoints.getAllOrders,
      token: token,
      data: body,
    );

    final List<dynamic> data = response['data']['items'];
    return data.map((json) => OrderModel.fromJson(json)).toList();
  }

  Future<Map<String, dynamic>> updateOrderStatus({required UpdateOrderStatusParams params}) async {
    final String token = cacheHelper.getAuthToken();

    final response = await api.post(
      EndPoints.updateOrderStatus,
      token: token,
      data: params.toJson(),
    );

    return {
      'message': response['message'] as String,
    };
  }

}