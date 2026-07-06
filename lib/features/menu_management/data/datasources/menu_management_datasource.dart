import 'package:select_dashboard/core/databases/api/api_consumer.dart';
import 'package:select_dashboard/core/databases/api/end_points.dart';
import 'package:select_dashboard/core/databases/cache/cache_helper.dart';
import 'package:select_dashboard/core/params/menu_management/add_category_params.dart';
import 'package:select_dashboard/core/params/menu_management/add_items_params.dart';
import 'package:select_dashboard/core/params/menu_management/add_modifier_params.dart';
import 'package:select_dashboard/core/params/menu_management/add_modifiers_group_params.dart';
import 'package:select_dashboard/core/params/menu_management/create_and_update_combo_params.dart';
import 'package:select_dashboard/features/menu_management/data/models/catalog/item_model.dart';
import 'package:select_dashboard/features/menu_management/data/models/catalog/main_category_model.dart';
import 'package:select_dashboard/features/menu_management/data/models/combos/combo_model.dart';
import 'package:select_dashboard/features/menu_management/data/models/modifiers/modifier_group_model.dart';
import 'package:select_dashboard/features/menu_management/data/models/modifiers/modifier_model.dart';

class MenuManagementDatasource {

  final ApiConsumer api;
  final CacheHelper cacheHelper;

  MenuManagementDatasource({required this.api, required this.cacheHelper});

  // Catalog
  Future<List<MainCategoryModel>> getAllCategories({required int restaurantId}) async {
    final String token = cacheHelper.getAuthToken();

    final response = await api.post(
      EndPoints.getMainCategories,
      token: token,
      data: {
        "restaurant_id": restaurantId,
        "pageSize": 100,
      },
    );

    final List<dynamic> items = response['data']['items'] as List<dynamic>;
    return items.map((json) => MainCategoryModel.fromJson(json)).toList();
  }

  Future<List<ItemModel>> getItemsByCategory({required int restaurantId, required int categoryId}) async {
    final String token = cacheHelper.getAuthToken();

    final response = await api.post(
      EndPoints.getItemsByCategory,
      token: token,
      data: {
        "restaurant_id": restaurantId,
        "category_id": categoryId,
        "skip": 0,
        "limit": 100,
      },
    );

    final List<dynamic> items = response['data']['items'] as List<dynamic>;
    return items.map((json) => ItemModel.fromJson(json)).toList();
  }

  Future<Map<String, dynamic>> addCategory({required AddCategoryParams params}) async {
    final String token = cacheHelper.getAuthToken();

    var body = {
      "restaurant_id": params.restaurantId,
      "name_ar": params.nameAr,
      "name_en": params.nameEn,
      "image": params.image,
      "is_active": params.isActive,
    };

    final response = await api.post(
      EndPoints.addCategory,
      token: token,
      data: body,
    );

    return {
      'message': response['message'] as String,
      //هاااام
      //هون بدي رجع الـ new category id منشان بعد نجاح الإضافة ساويها هية الـ selected
      'categoryId': response['data']['id'] as int,
    };
  }

  Future<Map<String, dynamic>> addItem({required AddItemParams params}) async {
    final String token = cacheHelper.getAuthToken();

    var body = {
      "restaurant_id": params.restaurantId,
      "category_id": params.categoryId,
      "name_ar": params.nameAr,
      "name_en": params.nameEn,
      "description_ar": params.descriptionAr,
      "description_en": params.descriptionEn,
      "price": params.price,
      "image": params.image,
      "is_active": params.isActive,
    };

    final response = await api.post(
      EndPoints.addItem,
      token: token,
      data: body,
    );

    return {
      'message': response['message'] as String,
    };
  }

  Future<Map<String, dynamic>> deleteItem({required int itemId}) async {
    final String token = cacheHelper.getAuthToken();

    var body = {
      "item_id": itemId,
    };

    final response = await api.post(
      EndPoints.deleteItem,
      token: token,
      data: body,
    );

    return {
      'message': response['message'] as String,
    };
  }

  Future<Map<String, dynamic>> toggleItemActive({required int itemId, required bool isActive}) async {
    final String token = cacheHelper.getAuthToken();

    var body = {
      "item_id": itemId,
      "is_active": isActive,
    };

    final response = await api.post(
      EndPoints.toggleItemActive,
      token: token,
      data: body,
    );

    return {
      'message': response['message'] as String,
    };
  }

  Future<Map<String, dynamic>> toggleCategoryStatus({required int categoryId, required bool isActive}) async {
    final String token = cacheHelper.getAuthToken();

    var body = {
      "category_id": categoryId,
      "is_active": isActive,
    };


    final response = await api.post(
      EndPoints.toggleCategoryStatus,
      token: token,
      data: body,
    );

    return {
      'message': response['message'] as String,
    };
  }

  // Modifiers
  Future<List<ModifierGroupModel>> getModifiersGroups({required int restaurantId, required int pageNumber}) async {
    final String token = cacheHelper.getAuthToken();

    final Map<String, dynamic> body = {
      "restaurant_id": restaurantId,
      "pageNumber": pageNumber,
      "pageSize": 10,
    };

    final response = await api.post(
      EndPoints.getModifiersGroups,
      token: token,
      data: body,
    );

    final List<dynamic> data = response['data']['items'];
    return data.map((json) => ModifierGroupModel.fromJson(json)).toList();
  }

  Future<List<ModifierModel>> getModifiersByGroup({required int groupId, /*required int pageNumber*/}) async {
    final String token = cacheHelper.getAuthToken();

    final response = await api.post(
      EndPoints.getModifiersByGroup,
      token: token,
      data: {
        "group_id": groupId,
        "pageNumber": 1,
        "pageSize": 100,
      },
    );

    final List<dynamic> items = response['data']['items'] as List<dynamic>;
    return items.map((json) => ModifierModel.fromJson(json)).toList();
  }

  Future<ModifierModel> toggleModifierStatus({required int modifierId, required bool isActive}) async {
    final String token = cacheHelper.getAuthToken();

    final response = await api.post(
      EndPoints.toggleModifierStatus,
      token: token,
      data: {
        "id": modifierId,
        "is_active": isActive,
      },
    );

    return ModifierModel.fromJson(response['data']);
  }

  Future<Map<String, dynamic>> deleteModifiersGroup({required int groupId}) async {
    final String token = cacheHelper.getAuthToken();

    var body = {
      "group_id": groupId,
    };

    final response = await api.post(
      EndPoints.deleteModifiersGroup,
      token: token,
      data: body,
    );

    return {
      'message': response['message'] as String,
    };
  }

  Future<Map<String, dynamic>> addModifier({required AddModifierParams params}) async {
    final String token = cacheHelper.getAuthToken();

    var body = {
      "group_id": params.groupId,
      "restaurant_id": params.restaurantId,
      "name_ar": params.nameAr,
      "name_en": params.nameEn,
      "price": params.price,
      "is_active": params.isActive,
    };

    final response = await api.post(
      EndPoints.addModifier,
      token: token,
      data: body,
    );

    return {
      'message': response['message'] as String,
    };
  }

  Future<Map<String, dynamic>> addModifiersGroup({required AddModifiersGroupParams params}) async {
    final String token = cacheHelper.getAuthToken();

    final response = await api.post(
      EndPoints.addModifiersGroup,
      token: token,
      data: params.toJson(),
    );

    return {
      'message': response['message'] as String,
      'groupId': response['data']['id'] as int,
    };
  }

  // Combos
  Future<List<ComboModel>> getAllCombos({required int restaurantId, required int pageNumber}) async {
    final String token = cacheHelper.getAuthToken();

    final Map<String, dynamic> body = {
      "restaurant_id": restaurantId,
      "pageNumber": pageNumber,
      "pageSize": 10,
    };

    final response = await api.post(
      EndPoints.getAllCombos,
      token: token,
      data: body,
    );

    final data = response['data'];

    final items = data['items'] as List<dynamic>;

    return items.map((json) => ComboModel.fromJson(json)).toList();
  }

  Future<Map<String, dynamic>> createCombo({required CreateAndUpdateComboParams params}) async {
    final String token = cacheHelper.getAuthToken();

    final response = await api.post(
      EndPoints.createAndUpdateCombo,
      token: token,
      data: params.toJson(),
    );

    return {
      'message': response['message'] as String,
    };
  }

  Future<dynamic> toggleComboStatus({required int comboId, required bool isActive}) async {
    final String token = cacheHelper.getAuthToken();

    final response = await api.post(
      EndPoints.toggleComboStatus,
      token: token,
      data: {
        "combo_id": comboId,
        "is_active": isActive,
      },
    );

    return {
      'message': response['message'] as String,
    };
  }

  Future<dynamic> deleteCombo({required int comboId}) async {
    final String token = cacheHelper.getAuthToken();

    final response = await api.post(
      EndPoints.deleteCombo,
      token: token,
      data: {
        "combo_id": comboId,
      },
    );

    return {
      'message': response['message'] as String,
    };
  }

  Future<Map<String, dynamic>> updateCombo({required CreateAndUpdateComboParams params}) async {
    final String token = cacheHelper.getAuthToken();

    final response = await api.post(
      EndPoints.createAndUpdateCombo,
      token: token,
      data: params.toJson(),
    );

    return {
      'message': response['message'] as String,
    };
  }

}
