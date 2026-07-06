import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/tables/add_reservation_params.dart';
import 'package:select_dashboard/core/utils/handle_repository_call.dart';
import 'package:select_dashboard/features/tables/data/datasources/tables_remote_datasource.dart';
import 'package:select_dashboard/features/tables/data/models/section_model.dart';
import 'package:select_dashboard/features/tables/data/models/tables_result_model.dart';
import 'package:select_dashboard/features/tables/domain/entities/section_entity.dart';
import 'package:select_dashboard/features/tables/domain/entities/table_entity.dart';
import 'package:select_dashboard/features/tables/domain/repositories/tables_repository.dart';

class TablesRepositoryImpl extends TablesRepository {
  final TablesRemoteDatasource remoteDatasource;

  TablesRepositoryImpl({required this.remoteDatasource});

  @override
  Future<Either<Failure, TablesResultModel>> getTablesByRestaurant({
    required int restaurantId,
    int? sectionId,
    int? status,
    required int pageNumber,
  }) async {
    return handleRepositoryCall(() => remoteDatasource.getTablesByRestaurant(
      restaurantId: restaurantId,
      sectionId: sectionId,
      status: status,
      pageNumber: pageNumber,
    ));
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> addTable({required TableEntity table}) async {
    return handleRepositoryCall(() async {
      final result = await remoteDatasource.addTable(table: table);
      return result; // result contains {'message': ..., 'table': ...}
    });
  }

  @override
  Future<Either<Failure, dynamic>> deleteTable({required int tableId}) async {
    return handleRepositoryCall(() async {
      var response = await remoteDatasource.deleteTable(tableId: tableId);
      return response; // result contains {'message': ..., 'table': ...}
    });
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> toggleTableStatus({required int tableId, required bool isActive}) async {
    return handleRepositoryCall(() async {
      var response = await remoteDatasource.toggleTableStatus(tableId: tableId, isActive: isActive);
      return response; // result contains {'message': ..., 'table': ...}
    });
  }

  @override
  Future<Either<Failure, List<SectionModel>>> getSectionsByRestaurant({required int restaurantId}) async {
    return handleRepositoryCall(() => remoteDatasource.getSectionsByRestaurant(restaurantId: restaurantId));
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> addSection({required SectionEntity section}) async {
    return handleRepositoryCall(() => remoteDatasource.addSection(section: section));
  }

  @override
  Future<Either<Failure, dynamic>> addReservation({required AddReservationParams params}) async {
    return handleRepositoryCall(() => remoteDatasource.addReservation(params: params));
  }
}