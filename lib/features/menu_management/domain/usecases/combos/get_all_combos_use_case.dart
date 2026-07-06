import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/combos/combo_entity.dart';
import 'package:select_dashboard/features/menu_management/domain/repositories/menu_management_repository.dart';

class GetAllCombosUseCase {
  final MenuManagementRepository menuManagementRepository;

  GetAllCombosUseCase({required this.menuManagementRepository});

  Future<Either<Failure, List<ComboEntity>>> call({required int restaurantId, required int pageNumber}) {
    return menuManagementRepository.getAllCombos(restaurantId: restaurantId, pageNumber: pageNumber);
  }

}