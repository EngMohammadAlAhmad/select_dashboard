import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/taxes/domain/repositories/taxes_repository.dart';

class DeleteTaxTypeUseCase {
  final TaxesRepository taxesRepository;

  DeleteTaxTypeUseCase({required this.taxesRepository});

  Future<Either<Failure, dynamic>> call({required int id, required int restaurantId}) {
    return taxesRepository.deleteTaxType(id: id, restaurantId: restaurantId);
  }

}