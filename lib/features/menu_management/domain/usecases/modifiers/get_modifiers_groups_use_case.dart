import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/modifiers/modifier_group_entity.dart';
import 'package:select_dashboard/features/menu_management/domain/repositories/menu_management_repository.dart';

class GetModifiersGroupsUseCase {
  final MenuManagementRepository menuManagementRepository;

  GetModifiersGroupsUseCase({required this.menuManagementRepository});

  Future<Either<Failure, List<ModifierGroupEntity>>> call({
    required int restaurantId,
    required int pageNumber,
  }) {
    return menuManagementRepository.getModifiersGroups(
      restaurantId: restaurantId,
      pageNumber: pageNumber,
    );
  }

}