import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/menu_management/add_category_params.dart';
import 'package:select_dashboard/features/menu_management/domain/repositories/menu_management_repository.dart';

class AddCategoryUseCase {
  final MenuManagementRepository menuManagementRepository;

  AddCategoryUseCase({required this.menuManagementRepository});

  Future<Either<Failure, dynamic>> call({required AddCategoryParams params}) {
    return menuManagementRepository.addCategory(params: params);
  }
}

