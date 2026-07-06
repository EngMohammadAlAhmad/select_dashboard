import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/tables/add_reservation_params.dart';
import 'package:select_dashboard/features/tables/domain/repositories/tables_repository.dart';

class AddReservationUseCase {
  final TablesRepository tablesRepository;

  AddReservationUseCase({required this.tablesRepository});

  Future<Either<Failure, dynamic>> call({required AddReservationParams params}) {
    return tablesRepository.addReservation(params: params);
  }
}
