import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/tables/domain/repositories/tables_repository.dart';

class DeleteTableUseCase {
  final TablesRepository tablesRepository;

  DeleteTableUseCase({required this.tablesRepository});

  Future<Either<Failure, dynamic>> call({required int tableId}) {
    return tablesRepository.deleteTable(tableId: tableId);
  }

}