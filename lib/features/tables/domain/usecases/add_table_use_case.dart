import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/tables/domain/entities/table_entity.dart';
import 'package:select_dashboard/features/tables/domain/repositories/tables_repository.dart';

class AddTableUseCase {
  final TablesRepository tablesRepository;

  AddTableUseCase({required this.tablesRepository});

  Future<Either<Failure, dynamic>> call({required TableEntity table}) {
    return tablesRepository.addTable(table: table);
    // ignore returned List<TableEntity>, we will re-fetch
    //return result.fold((l) => Left(l), (r) => Right(r));
  }
}


/*
class AddTableUseCase {
  final TablesRepository tablesRepository;

  AddTableUseCase({required this.tablesRepository});

  Future<Either<Failure, dynamic>> call({required TableEntity table}) async {
    final result = await tablesRepository.addTable(table: table);
    // ignore returned List<TableEntity>, we will re-fetch
    return result.fold((l) => Left(l), (r) => Right(r));
  }
}
*/

