import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/menu_management/domain/repositories/menu_management_repository.dart';

class ToggleComboStatusUseCase {
  final MenuManagementRepository menuManagementRepository;

  ToggleComboStatusUseCase({required this.menuManagementRepository});

  Future<Either<Failure, dynamic>> call({required int comboId, required bool isActive}) {
    return menuManagementRepository.toggleComboStatus(comboId: comboId, isActive: isActive);
  }

}