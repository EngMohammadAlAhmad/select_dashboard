import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/catalog/item_entity.dart';
import 'package:select_dashboard/features/menu_management/domain/repositories/menu_management_repository.dart';

class GetItemsByCategoryUseCase {
  final MenuManagementRepository menuManagementRepository;

  GetItemsByCategoryUseCase({required this.menuManagementRepository});

  Future<Either<Failure, List<ItemEntity>>> call({required int restaurantId, required int categoryId}) {
    return menuManagementRepository.getItemsByCategory(restaurantId: restaurantId, categoryId: categoryId);
  }

}