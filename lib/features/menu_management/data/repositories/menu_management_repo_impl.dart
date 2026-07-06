import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/menu_management/add_category_params.dart';
import 'package:select_dashboard/core/params/menu_management/add_items_params.dart';
import 'package:select_dashboard/core/params/menu_management/add_modifier_params.dart';
import 'package:select_dashboard/core/params/menu_management/add_modifiers_group_params.dart';
import 'package:select_dashboard/core/params/menu_management/create_and_update_combo_params.dart';
import 'package:select_dashboard/core/utils/handle_repository_call.dart';
import 'package:select_dashboard/features/menu_management/data/datasources/menu_management_datasource.dart';
import 'package:select_dashboard/features/menu_management/data/models/catalog/main_category_model.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/catalog/item_entity.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/combos/combo_entity.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/modifiers/modifier_entity.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/modifiers/modifier_group_entity.dart';
import 'package:select_dashboard/features/menu_management/domain/repositories/menu_management_repository.dart';

class MenuManagementRepositoryImpl extends MenuManagementRepository {

  final MenuManagementDatasource menuManagementDatasource;

  MenuManagementRepositoryImpl({required this.menuManagementDatasource});

  @override
  Future<Either<Failure, List<MainCategoryModel>>> getAllCategories({required int restaurantId}) async {
    return handleRepositoryCall(() => menuManagementDatasource.getAllCategories(restaurantId: restaurantId));
  }

  @override
  Future<Either<Failure, List<ItemEntity>>> getItemsByCategory({required int restaurantId, required int categoryId}) async {
    return handleRepositoryCall(() => menuManagementDatasource.getItemsByCategory(
      restaurantId: restaurantId,
      categoryId: categoryId,
    ));
  }

  @override
  Future<Either<Failure, dynamic>> addCategory({required AddCategoryParams params}) async {
    return handleRepositoryCall(() => menuManagementDatasource.addCategory(params: params));
  }

  @override
  Future<Either<Failure, dynamic>> addItem({required AddItemParams params}) async {
    return handleRepositoryCall(() => menuManagementDatasource.addItem(params: params));
  }

  @override
  Future<Either<Failure, dynamic>> deleteItem({required int itemId}) async {
    return handleRepositoryCall(() => menuManagementDatasource.deleteItem(itemId: itemId));
  }

  @override
  Future<Either<Failure, dynamic>> toggleCategoryStatus({required int categoryId, required bool isActive}) async {
    return handleRepositoryCall(() => menuManagementDatasource.toggleCategoryStatus(
      categoryId: categoryId,
      isActive: isActive,
    ));
  }

  @override
  Future<Either<Failure, dynamic>> toggleItemActive({required int itemId, required bool isActive}) async {
    return handleRepositoryCall(() => menuManagementDatasource.toggleItemActive(
      itemId: itemId,
      isActive: isActive,
    ));
  }

  @override
  Future<Either<Failure, List<ModifierGroupEntity>>> getModifiersGroups({required int restaurantId, required int pageNumber}) async {
    return handleRepositoryCall(() => menuManagementDatasource.getModifiersGroups(
      restaurantId: restaurantId,
      pageNumber: pageNumber,
    ));
  }

  @override
  Future<Either<Failure, List<ModifierEntity>>> getModifiersByGroup({required int groupId}) async {
    return handleRepositoryCall(() => menuManagementDatasource.getModifiersByGroup(groupId: groupId));
  }

  @override
  Future<Either<Failure, ModifierEntity>> toggleModifierStatus({required int modifierId, required bool isActive}) async {
    return handleRepositoryCall(() => menuManagementDatasource.toggleModifierStatus(
      modifierId: modifierId,
      isActive: isActive,
    ));
  }

  @override
  Future<Either<Failure, dynamic>> deleteModifiersGroup({required int groupId}) async {
    return handleRepositoryCall(() => menuManagementDatasource.deleteModifiersGroup(groupId: groupId));
  }

  @override
  Future<Either<Failure, dynamic>> addModifier({required AddModifierParams params}) async {
    return handleRepositoryCall(() => menuManagementDatasource.addModifier(params: params));
  }

  @override
  Future<Either<Failure, dynamic>> addModifiersGroup({required AddModifiersGroupParams params}) async {
    return handleRepositoryCall(() => menuManagementDatasource.addModifiersGroup(params: params));
  }

  @override
  Future<Either<Failure, List<ComboEntity>>> getAllCombos({required int restaurantId, required int pageNumber}) async {
    return handleRepositoryCall(() => menuManagementDatasource.getAllCombos(
      restaurantId: restaurantId,
      pageNumber: pageNumber,
    ));
  }

  @override
  Future<Either<Failure, dynamic>> createCombo({required CreateAndUpdateComboParams params}) async {
    return handleRepositoryCall(() => menuManagementDatasource.createCombo(params: params));
  }

  @override
  Future<Either<Failure, dynamic>> toggleComboStatus({required int comboId, required bool isActive}) async {
    return handleRepositoryCall(() => menuManagementDatasource.toggleComboStatus(
      comboId: comboId,
      isActive: isActive,
    ));
  }

  @override
  Future<Either<Failure, dynamic>> deleteCombo({required int comboId}) async {
    return handleRepositoryCall(() => menuManagementDatasource.deleteCombo(comboId: comboId));
  }

  @override
  Future<Either<Failure, dynamic>> updateCombo({required CreateAndUpdateComboParams params}) async {
    return handleRepositoryCall(() => menuManagementDatasource.updateCombo(params: params));
  }
}