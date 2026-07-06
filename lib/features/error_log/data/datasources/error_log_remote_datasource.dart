import 'package:select_dashboard/core/databases/api/api_consumer.dart';
import 'package:select_dashboard/core/databases/api/end_points.dart';
import 'package:select_dashboard/core/databases/cache/cache_helper.dart';
import 'package:select_dashboard/features/error_log/data/models/error_log_model.dart';

class ErrorLogRemoteDatasource {
  final ApiConsumer api;
  final CacheHelper cacheHelper;

  ErrorLogRemoteDatasource({required this.api, required this.cacheHelper});

  Future<List<ErrorLogModel>> getErrorLogs({
    required int pageNumber,
  }) async {
    final String token = cacheHelper.getAuthToken();

    final Map<String, dynamic> body = {
      "pageNumber": pageNumber,
      "pageSize": 10,
    };

    final response = await api.post(
      EndPoints.getErrorLogs,
      token: token,
      data: body,
    );

    final List<dynamic> data = response['data']['items'];
    return data.map((json) => ErrorLogModel.fromJson(json)).toList();
  }

}