import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/modifiers/modifier_entity.dart';
import 'package:select_dashboard/features/menu_management/domain/repositories/menu_management_repository.dart';

class GeModifiersByGroupUseCase {
  final MenuManagementRepository menuManagementRepository;

  GeModifiersByGroupUseCase({required this.menuManagementRepository});

  Future<Either<Failure, List<ModifierEntity>>> call({
    required int groupId,
    //required int pageNumber,
  }) {
    return menuManagementRepository.getModifiersByGroup(
      groupId: groupId,
      //pageNumber: pageNumber,
    );
  }
}