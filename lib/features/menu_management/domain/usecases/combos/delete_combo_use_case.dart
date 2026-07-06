import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/menu_management/domain/repositories/menu_management_repository.dart';

class DeleteComboUseCase {
  final MenuManagementRepository menuManagementRepository;

  DeleteComboUseCase({required this.menuManagementRepository});

  Future<Either<Failure, dynamic>> call({required int comboId}) {
    return menuManagementRepository.deleteCombo(comboId: comboId);
  }

}