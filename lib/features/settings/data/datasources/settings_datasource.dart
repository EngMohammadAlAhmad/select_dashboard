import 'package:select_dashboard/core/databases/api/api_consumer.dart';
import 'package:select_dashboard/core/databases/api/end_points.dart';
import 'package:select_dashboard/core/databases/cache/cache_helper.dart';
import 'package:select_dashboard/core/params/change_password_params.dart';
class SettingsDatasource {
  final ApiConsumer api;
  final CacheHelper cacheHelper;

  SettingsDatasource({required this.api, required this.cacheHelper});

  Future<Map<String, dynamic>> changePassword({required ChangePasswordParams params}) async {
    final String token = cacheHelper.getAuthToken();

    final response = await api.post(
      EndPoints.changePassword,
      token: token,
      data: params.toJson(),
    );

    return {
      'message': response['message'] as String,
    };
  }

}
