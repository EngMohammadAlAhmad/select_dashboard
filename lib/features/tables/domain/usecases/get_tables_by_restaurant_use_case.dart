import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/tables/domain/entities/tables_result_entity.dart';
import 'package:select_dashboard/features/tables/domain/repositories/tables_repository.dart';

class GetTablesByRestaurantUseCase {
  final TablesRepository tablesRepository;

  GetTablesByRestaurantUseCase({required this.tablesRepository});

  Future<Either<Failure, TablesResultEntity>> call({
    required int restaurantId,
    int? sectionId,
    int? status,
    required int pageNumber,
  }) {
    return tablesRepository.getTablesByRestaurant(
      restaurantId: restaurantId,
      sectionId: sectionId,
      status: status,
      pageNumber: pageNumber,
    );
  }

}