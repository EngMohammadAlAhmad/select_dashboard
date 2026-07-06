import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/menu_management/add_modifier_params.dart';
import 'package:select_dashboard/features/menu_management/domain/repositories/menu_management_repository.dart';

class AddModifierUseCase {
  final MenuManagementRepository menuManagementRepository;

  AddModifierUseCase({required this.menuManagementRepository});

  Future<Either<Failure, dynamic>> call({required AddModifierParams params}) {
    return menuManagementRepository.addModifier(params: params);
  }
}

