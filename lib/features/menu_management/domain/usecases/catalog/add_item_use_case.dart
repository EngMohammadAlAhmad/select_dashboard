import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/menu_management/add_items_params.dart';
import 'package:select_dashboard/features/menu_management/domain/repositories/menu_management_repository.dart';

class AddItemUseCase {
  final MenuManagementRepository menuManagementRepository;

  AddItemUseCase({required this.menuManagementRepository});

  Future<Either<Failure, dynamic>> call({required AddItemParams params}) {
    return menuManagementRepository.addItem(params: params);
  }
}

