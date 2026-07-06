import 'package:select_dashboard/core/databases/api/api_consumer.dart';
import 'package:select_dashboard/core/databases/api/end_points.dart';
import 'package:select_dashboard/core/databases/cache/cache_helper.dart';
import 'package:select_dashboard/core/params/tables/add_reservation_params.dart';
import 'package:select_dashboard/features/tables/data/models/section_model.dart';
import 'package:select_dashboard/features/tables/data/models/table_model.dart';
import 'package:select_dashboard/features/tables/data/models/tables_result_model.dart';
import 'package:select_dashboard/features/tables/domain/entities/section_entity.dart';
import 'package:select_dashboard/features/tables/domain/entities/table_entity.dart';

class TablesRemoteDatasource {
  final ApiConsumer api;
  final CacheHelper cacheHelper;

  TablesRemoteDatasource({required this.api, required this.cacheHelper});

  Future<TablesResultModel> getTablesByRestaurant({
    required int restaurantId,
    int? sectionId,
    int? status,
    required int pageNumber,
  }) async {
    final String token = cacheHelper.getAuthToken();

    final Map<String, dynamic> body = {
      "restaurant_id": restaurantId,
      "pageNumber": pageNumber,
      "pageSize": 10,
    };

    if (sectionId != null) {
      body["section_id"] = sectionId;
    }

    if (status != null) {
      body["status"] = status;
    }

    final response = await api.post(
      EndPoints.getTablesByRestaurant,
      token: token,
      data: body,
    );

    return TablesResultModel.fromJson(response['data']);
  }

  Future<Map<String, dynamic>> addTable({required TableEntity table}) async {
    final String token = cacheHelper.getAuthToken();

    var body = {
      "restaurant_id": table.restaurantId,
      "table_number": table.tableNumber,
      "is_active": table.isActive,
      "section_id": table.sectionId,
      "seats": table.seats,
    };

    final response = await api.post(
      EndPoints.addTable,
      token: token,
      data: body,
    );

    return {
      'message': response['message'] as String,
      'table': TableModel.fromJson(response['data']),
    };
  }

  Future<Map<String, dynamic>> deleteTable({required int tableId}) async {
    final String token = cacheHelper.getAuthToken();

    var body = {"table_id": tableId};

    final response = await api.post(
      EndPoints.deleteTable,
      token: token,
      data: body,
    );

    return {
      'message': response['message'] as String,
    };
  }

  Future<Map<String, dynamic>> toggleTableStatus({
    required int tableId,
    required bool isActive,
  }) async {
    final String token = cacheHelper.getAuthToken();

    var body = {
      "table_id": tableId,
      "is_active": isActive,
    };

    final response = await api.post(
      EndPoints.toggleTableStatus,
      token: token,
      data: body,
    );

    return {
      'message': response['message'] as String,
      'table': TableModel.fromJson(response['data']),
    };
  }

  Future<List<SectionModel>> getSectionsByRestaurant({
    required int restaurantId,
  }) async {
    final String token = cacheHelper.getAuthToken();

    var body = {
      "restaurant_id": restaurantId,
      "skip": 0,
      "limit": 100,
    };

    final response = await api.post(
      EndPoints.getSectionsByRestaurant,
      token: token,
      data: body,
    );

    final List<dynamic> data = response['data']['items'];
    return data.map((json) => SectionModel.fromJson(json)).toList();
  }

  Future<Map<String, dynamic>> addSection({
    required SectionEntity section,
  }) async {
    final String token = cacheHelper.getAuthToken();

    var body = {
      "restaurant_id": section.restaurantId,
      "name_ar": section.nameAr,
      "name_en": section.nameEn,
      "description_en": section.descriptionEn,
      "description_ar": section.descriptionAr,
    };

    final response = await api.post(
      EndPoints.addSection,
      token: token,
      data: body,
    );

    return {
      'message': response['message'] as String,
      'section': SectionModel.fromJson(response['data']),
    };
  }

  Future<Map<String, dynamic>> addReservation({required AddReservationParams params}) async {
    final String token = cacheHelper.getAuthToken();

    final response = await api.post(
      EndPoints.reserveTable,
      token: token,
      data: params.toJson(),
    );

    return {
      'message': response['message'] as String,
    };
  }

}