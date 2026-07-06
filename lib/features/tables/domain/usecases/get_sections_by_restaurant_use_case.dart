import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/tables/domain/entities/section_entity.dart';
import 'package:select_dashboard/features/tables/domain/repositories/tables_repository.dart';

class GetSectionsByRestaurantUseCase {
  final TablesRepository tablesRepository;

  GetSectionsByRestaurantUseCase({required this.tablesRepository});

  Future<Either<Failure, List<SectionEntity>>> call({required int restaurantId}) {
    return tablesRepository.getSectionsByRestaurant(restaurantId: restaurantId);
  }

}