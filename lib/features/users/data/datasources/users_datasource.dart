import 'package:select_dashboard/core/databases/api/api_consumer.dart';
import 'package:select_dashboard/core/databases/api/end_points.dart';
import 'package:select_dashboard/core/databases/cache/cache_helper.dart';
import 'package:select_dashboard/core/params/users/add_user_params.dart';
import 'package:select_dashboard/features/users/data/models/user_model.dart';

class UsersDatasource {
  final ApiConsumer api;
  final CacheHelper cacheHelper;

  UsersDatasource({required this.api, required this.cacheHelper});

  Future<UserModel> getUserInfo() async {
    final String token = cacheHelper.getAuthToken();

    final response = await api.get(
      EndPoints.info,
      token: token,
    );
    return UserModel.fromJson(response['data']);
  }

  Future<Map<String, dynamic>> addUser({required AddUserParams params}) async {
    final String token = cacheHelper.getAuthToken();

    final response = await api.post(
      EndPoints.addUser,
      token: token,
      data: params.toJson(),
    );

    return {
      'message': response['message'] as String,
    };
  }

  Future<List<UserModel>> getAllUsers({required int restaurantId}) async {
    final String token = cacheHelper.getAuthToken();

    final response = await api.post(
      EndPoints.getAllUsers,
      token: token,
      data: {
        "restaurant_id": restaurantId,
        "pageSize": 100,
      },
    );

    final List<dynamic> items = response['data']['items'] as List<dynamic>;
    return items.map((json) => UserModel.fromJson(json)).toList();
  }

}
