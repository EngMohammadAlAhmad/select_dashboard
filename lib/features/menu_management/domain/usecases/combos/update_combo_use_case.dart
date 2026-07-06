import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/menu_management/create_and_update_combo_params.dart';
import 'package:select_dashboard/features/menu_management/domain/repositories/menu_management_repository.dart';

class UpdateComboUseCase {
  final MenuManagementRepository menuManagementRepository;

  UpdateComboUseCase({required this.menuManagementRepository});

  Future<Either<Failure, dynamic>> call({required CreateAndUpdateComboParams params}) {
    return menuManagementRepository.updateCombo(params: params);
  }

}