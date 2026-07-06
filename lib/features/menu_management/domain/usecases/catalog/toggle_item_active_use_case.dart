import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/menu_management/domain/repositories/menu_management_repository.dart';

class ToggleItemActiveUseCase {
  final MenuManagementRepository menuManagementRepository;

  ToggleItemActiveUseCase({required this.menuManagementRepository});

  Future<Either<Failure, dynamic>> call({required int itemId, required bool isActive}) {
    return menuManagementRepository.toggleItemActive(itemId: itemId, isActive: isActive);
  }

}