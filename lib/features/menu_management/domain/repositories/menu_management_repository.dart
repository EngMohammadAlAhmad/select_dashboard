
import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/menu_management/add_category_params.dart';
import 'package:select_dashboard/core/params/menu_management/add_items_params.dart';
import 'package:select_dashboard/core/params/menu_management/add_modifier_params.dart';
import 'package:select_dashboard/core/params/menu_management/add_modifiers_group_params.dart';
import 'package:select_dashboard/core/params/menu_management/create_and_update_combo_params.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/catalog/item_entity.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/catalog/main_category_entity.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/combos/combo_entity.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/modifiers/modifier_entity.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/modifiers/modifier_group_entity.dart';

abstract class MenuManagementRepository {

  // Catalog
  Future<Either<Failure, List<MainCategoryEntity>>> getAllCategories({required int restaurantId});
  Future<Either<Failure, List<ItemEntity>>> getItemsByCategory({required int restaurantId, required int categoryId});
  Future<Either<Failure, dynamic>> addCategory({required AddCategoryParams params});
  Future<Either<Failure, dynamic>> addItem({required AddItemParams params});
  Future<Either<Failure, dynamic>> deleteItem({required int itemId});
  Future<Either<Failure, dynamic>> toggleItemActive({required int itemId, required bool isActive});
  Future<Either<Failure, dynamic>> toggleCategoryStatus({required int categoryId, required bool isActive});

  // Modifiers
  Future<Either<Failure, List<ModifierGroupEntity>>> getModifiersGroups({
    required int restaurantId,
    required int pageNumber,
  });
  Future<Either<Failure, List<ModifierEntity>>> getModifiersByGroup({
    required int groupId,
    //required int pageNumber,
  });
  Future<Either<Failure, ModifierEntity>> toggleModifierStatus({required int modifierId, required bool isActive});
  Future<Either<Failure, dynamic>> deleteModifiersGroup({required int groupId});
  Future<Either<Failure, dynamic>> addModifier({required AddModifierParams params});
  Future<Either<Failure, dynamic>> addModifiersGroup({required AddModifiersGroupParams params});

  // Combos
  Future<Either<Failure, List<ComboEntity>>> getAllCombos({
    required int restaurantId,
    required int pageNumber,
  });
  Future<Either<Failure, dynamic>> createCombo({required CreateAndUpdateComboParams params});
  Future<Either<Failure, dynamic>> toggleComboStatus({required int comboId, required bool isActive});
  Future<Either<Failure, dynamic>> deleteCombo({required int comboId});
  Future<Either<Failure, dynamic>> updateCombo({required CreateAndUpdateComboParams params});

}
