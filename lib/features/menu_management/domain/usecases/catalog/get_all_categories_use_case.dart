import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/catalog/main_category_entity.dart';
import 'package:select_dashboard/features/menu_management/domain/repositories/menu_management_repository.dart';

class GetAllCategoriesUseCase {
  final MenuManagementRepository menuManagementRepository;

  GetAllCategoriesUseCase({required this.menuManagementRepository});

  Future<Either<Failure, List<MainCategoryEntity>>> call({required int restaurantId}) {
    return menuManagementRepository.getAllCategories(restaurantId: restaurantId);
  }

}