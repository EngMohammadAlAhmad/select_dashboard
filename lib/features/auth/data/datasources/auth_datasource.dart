import 'package:select_dashboard/core/databases/api/api_consumer.dart';
import 'package:select_dashboard/core/databases/api/end_points.dart';
import 'package:select_dashboard/core/databases/cache/cache_helper.dart';
import 'package:select_dashboard/core/params/login_params.dart';
import 'package:select_dashboard/core/routes/app_router.dart';
import 'package:select_dashboard/core/utils/strings.dart';
import 'package:select_dashboard/features/auth/data/models/login_model.dart';

class AuthDataSource {
  final ApiConsumer api;
  final CacheHelper cacheHelper;

  AuthDataSource({required this.api, required this.cacheHelper});

  Future<LoginModel> loginMethod({required LoginParams params}) async {
    final response = await api.post(EndPoints.login, queryParameters: params.toJson());
    return LoginModel.fromJson(response['data']);
  }

  Future<LoginModel> logout() async {
    await cacheHelper.removeData(key: Strings.LOGGED_KEY);
    await cacheHelper.removeData(key: Strings.REMEMBER_ME_KEY);
    await cacheHelper.deleteAuthToken();
    AuthSession.initialized = false;
    return LoginModel(token: '');
  }

}