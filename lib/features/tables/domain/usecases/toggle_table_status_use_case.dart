import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/tables/domain/repositories/tables_repository.dart';

class ToggleTableStatusUseCase {
  final TablesRepository tablesRepository;

  ToggleTableStatusUseCase({required this.tablesRepository});

  Future<Either<Failure, dynamic>> call({required int tableId, required bool isActive}) {
    return tablesRepository.toggleTableStatus(tableId: tableId, isActive: isActive);
  }

}