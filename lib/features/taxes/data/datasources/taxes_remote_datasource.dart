import 'package:select_dashboard/core/databases/api/api_consumer.dart';
import 'package:select_dashboard/core/databases/api/end_points.dart';
import 'package:select_dashboard/core/databases/cache/cache_helper.dart';
import 'package:select_dashboard/core/params/taxes/create_tax_rule_params.dart';
import 'package:select_dashboard/core/params/taxes/create_tax_type_params.dart';
import 'package:select_dashboard/core/params/taxes/update_tax_rule_params.dart';
import 'package:select_dashboard/core/params/taxes/update_tax_type_params.dart';
import 'package:select_dashboard/features/taxes/data/models/tax_rule_model.dart';
import 'package:select_dashboard/features/taxes/data/models/tax_type_model.dart';

class TaxesRemoteDatasource {

  final ApiConsumer api;
  final CacheHelper cacheHelper;

  TaxesRemoteDatasource({required this.api, required this.cacheHelper});

  Future<List<TaxTypeModel>> getAllTaxTypes({required int restaurantId}) async {
    final String token = cacheHelper.getAuthToken();

    var body = {
      "pageNumber": 1,
      "pageSize": 10,
      "restaurant_id": restaurantId,
    };

    final response = await api.post(
      EndPoints.getAllTaxTypes,
      token: token,
      data: body,
    );
    final List<dynamic> data = response['data']['items'];
    return data.map((json) => TaxTypeModel.fromJson(json)).toList();
  }

  Future<Map<String, dynamic>> createTaxType({required CreateTaxTypeParams params}) async {
    final String token = cacheHelper.getAuthToken();

    final response = await api.post(
      EndPoints.createTaxType,
      token: token,
      data: params.toJson(),
    );

    return {
      'message': response['message'] as String,
    };
  }

  Future<Map<String, dynamic>> deleteTaxType({required int id}) async {
    final String token = cacheHelper.getAuthToken();

    var body = {
      "id": id,
    };

    final response = await api.post(
      EndPoints.deleteTaxType,
      token: token,
      data: body,
    );

    return {
      'message': response['message'] as String,
    };
  }

  Future<Map<String, dynamic>> updateTaxType({required UpdateTaxTypeParams params}) async {
    final String token = cacheHelper.getAuthToken();

    final response = await api.post(
      EndPoints.updateTaxType,
      token: token,
      data: params.toJson(),
    );

    return {
      'message': response['message'] as String,
    };
  }

  Future<List<TaxRuleModel>> getAllTaxRules({required int restaurantId, required int taxTypeId}) async {
    final String token = cacheHelper.getAuthToken();

    var body = {
      "pageNumber": 1,
      "pageSize": 100,
      "restaurant_id": restaurantId,
      "tax_type_id": taxTypeId,
    };

    final response = await api.post(
      EndPoints.getAllTaxRules,
      token: token,
      data: body,
    );
    final List<dynamic> data = response['data']['items'];
    return data.map((json) => TaxRuleModel.fromJson(json)).toList();
  }

  Future<Map<String, dynamic>> createTaxRule({required CreateTaxRuleParams params}) async {
    final String token = cacheHelper.getAuthToken();

    final response = await api.post(
      EndPoints.createTaxRule,
      token: token,
      data: params.toJson(),
    );

    return {
      'message': response['message'] as String,
    };
  }

  Future<Map<String, dynamic>> deleteTaxRule({required int id}) async {
    final String token = cacheHelper.getAuthToken();

    var body = {
      "id": id,
    };

    final response = await api.post(
      EndPoints.deleteTaxRule,
      token: token,
      data: body,
    );

    return {
      'message': response['message'] as String,
    };
  }

  Future<Map<String, dynamic>> updateTaxRule({required UpdateTaxRuleParams params}) async {
    final String token = cacheHelper.getAuthToken();

    final response = await api.post(
      EndPoints.updateTaxRule,
      token: token,
      data: params.toJson(),
    );

    return {
      'message': response['message'] as String,
    };
  }

}

