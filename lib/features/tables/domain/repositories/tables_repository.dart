import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/tables/add_reservation_params.dart';
import 'package:select_dashboard/features/tables/domain/entities/section_entity.dart';
import 'package:select_dashboard/features/tables/domain/entities/table_entity.dart';
import 'package:select_dashboard/features/tables/domain/entities/tables_result_entity.dart';

abstract class TablesRepository {

  Future<Either<Failure, TablesResultEntity>> getTablesByRestaurant({
    required int restaurantId,
    int? sectionId,
    int? status,
    required int pageNumber,
  });

  Future<Either<Failure, dynamic>> addTable({required TableEntity table});
  Future<Either<Failure, dynamic>> deleteTable({required int tableId});
  Future<Either<Failure, dynamic>> toggleTableStatus({required int tableId, required bool isActive});
  Future<Either<Failure, List<SectionEntity>>> getSectionsByRestaurant({required int restaurantId});
  Future<Either<Failure, dynamic>> addSection({required SectionEntity section});
  Future<Either<Failure, dynamic>> addReservation({required AddReservationParams params});

}
