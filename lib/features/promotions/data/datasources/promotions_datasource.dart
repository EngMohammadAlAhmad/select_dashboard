import 'package:select_dashboard/core/databases/api/api_consumer.dart';
import 'package:select_dashboard/core/databases/api/end_points.dart';
import 'package:select_dashboard/core/databases/cache/cache_helper.dart';
import 'package:select_dashboard/core/params/promotions/add_promotion_params.dart';
import 'package:select_dashboard/features/promotions/data/models/promotion_item_model.dart';
import '../models/promotion_model.dart';

class PromotionsDatasource {
  final ApiConsumer api;
  final CacheHelper cacheHelper;

  PromotionsDatasource({required this.api, required this.cacheHelper});

  Future<List<PromotionModel>> getPromotions({
    required int restaurantId,
    required int pageNumber,
  }) async {
    final String token = cacheHelper.getAuthToken();

    final response = await api.post(
      EndPoints.getPromotions,
      token: token,
      data: {
        "restaurant_id": restaurantId,
        "pageNumber": pageNumber,
        "pageSize": 10,
      },
    );

    final List<dynamic> items = response['data']['items'] as List<dynamic>;
    return items.map((json) => PromotionModel.fromJson(json)).toList();
  }

  Future<Map<String, dynamic>> togglePromotionStatus({
    required int promotionId,
    required bool isActive,
  }) async {
    final String token = cacheHelper.getAuthToken();

    var body = {
      "promotion_id": promotionId,
      "is_active": isActive,
    };

    final response = await api.post(
      EndPoints.togglePromotionStatus,
      token: token,
      data: body,
    );

    return {
      'message': response['message'] as String,
    };
  }

  Future<Map<String, dynamic>> addPromotion({required AddPromotionParams params}) async {
    final String token = cacheHelper.getAuthToken();

    final response = await api.post(
      EndPoints.addPromotion,
      token: token,
      data: params.toJson(),
    );

    return {
      'message': response['message'] as String,
    };
  }

  Future<Map<String, dynamic>> deletePromotion({required int promotionId}) async {
      final String token = cacheHelper.getAuthToken();

      var body = {
        "promotion_id": promotionId,
      };

      final response = await api.post(
        EndPoints.deletePromotion,
        token: token,
        data: body,
      );

      return {
        'message': response['message'] as String,
      };
    }

  Future<List<PromotionItemModel>> getPromotionItems({
    required int promotionId,
  }) async {
    final String token = cacheHelper.getAuthToken();

    final response = await api.post(
      EndPoints.getPromotionItems,
      token: token,
      data: {
        "promotion_id": promotionId,
        "pageSize": 100,
      },
    );

    final List<dynamic> items = response['data']['items'] as List<dynamic>;
    return items.map((json) => PromotionItemModel.fromJson(json)).toList();
  }


}
