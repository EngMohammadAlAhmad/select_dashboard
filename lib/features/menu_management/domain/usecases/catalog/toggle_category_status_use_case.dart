import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/menu_management/domain/repositories/menu_management_repository.dart';

class ToggleCategoryStatusUseCase {
  final MenuManagementRepository menuManagementRepository;

  ToggleCategoryStatusUseCase({required this.menuManagementRepository});

  Future<Either<Failure, dynamic>> call({required int categoryId, required bool isActive}) {
    return menuManagementRepository.toggleCategoryStatus(categoryId: categoryId, isActive: isActive);
  }

}