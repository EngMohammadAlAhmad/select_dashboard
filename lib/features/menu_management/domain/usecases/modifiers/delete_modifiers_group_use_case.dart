import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/menu_management/domain/repositories/menu_management_repository.dart';

class DeleteModifiersGroupUseCase {
  final MenuManagementRepository menuManagementRepository;

  DeleteModifiersGroupUseCase({required this.menuManagementRepository});

  Future<Either<Failure, dynamic>> call({required int groupId}) {
    return menuManagementRepository.deleteModifiersGroup(groupId: groupId);
  }

}