import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/menu_management/add_modifiers_group_params.dart';
import 'package:select_dashboard/features/menu_management/domain/repositories/menu_management_repository.dart';

class AddModifiersGroupUseCase {
  final MenuManagementRepository menuManagementRepository;

  AddModifiersGroupUseCase({required this.menuManagementRepository});

  Future<Either<Failure, dynamic>> call({
    required AddModifiersGroupParams params,
  }) async {
    return await menuManagementRepository.addModifiersGroup(params: params);
  }
}