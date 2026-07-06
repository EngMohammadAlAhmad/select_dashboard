import 'package:select_dashboard/core/databases/api/api_consumer.dart';
import 'package:select_dashboard/core/databases/api/end_points.dart';
import 'package:select_dashboard/core/databases/cache/cache_helper.dart';
import 'package:select_dashboard/features/restaurants/data/models/restaurant_model.dart';

class RestaurantRemoteDatasource {

  final ApiConsumer api;
  final CacheHelper cacheHelper;

  RestaurantRemoteDatasource({required this.api, required this.cacheHelper});

  Future<List<RestaurantModel>> getAllRestaurants() async {
    final String token = cacheHelper.getAuthToken();

    var body = {
      "skip": 0,
      "limit": 100,
      "name_ar": "string",
      "name_en": "string",
      "is_active": true
    };

    final response = await api.post(
      EndPoints.restaurants,
      token: token,
      data: body,
    );
    final List<dynamic> data = response['data'];
    return data.map((json) => RestaurantModel.fromJson(json)).toList();
  }

  Future<RestaurantModel> getRestaurantById({required int restId}) async {
    final String token = cacheHelper.getAuthToken();

    var body = {
      "restaurant_id": restId,
      "skip": 0,
      "limit": 100,
    };

    final response = await api.post(
      EndPoints.restaurantById,
      token: token,
      data: body,
    );
    return RestaurantModel.fromJson(response['data']);
  }

  Future<Map<String, dynamic>> updateRestaurant({required RestaurantModel restaurant}) async {
    final String token = cacheHelper.getAuthToken();

    var body = restaurant.toJson();

    final response = await api.post(
      EndPoints.updateRestaurant,
      token: token,
      data: body,
    );
    return {
      'message': response['message'] as String,
    };
  }

  Future<Map<String, dynamic>> addRestaurant({required RestaurantModel restaurant}) async {
    final String token = cacheHelper.getAuthToken();

    //I create this body and don't do : var body = restaurant.toJson() because :
    // when adding , only send those params to the backend according to what the backend team told me
    var body = {
      "name_ar": restaurant.name_ar,
      "name_en": restaurant.name_en,
      "branch_code": restaurant.branchCode,
      "address": restaurant.address,
      "phone": restaurant.phone,
      "email": restaurant.email,
      "is_active": restaurant.isActive,
    };

    final response = await api.post(
      EndPoints.addRestaurant,
      token: token,
      data: body,
    );
    return {
      'message': response['message'] as String,
    };
  }

}

final emptyRestaurantModel = RestaurantModel(
  id: 0,
  parentId: 0,
  name_ar: '',
  name_en: '',
  branchCode: '',
  email: '',
  phone: '',
  address: '',
  openingHours: '',
  locationMapUrl: '',
  logoUrl: '',
  timeZone: '',
  currency: '',
  isActive: false,
);
