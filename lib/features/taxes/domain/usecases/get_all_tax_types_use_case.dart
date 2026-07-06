import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/taxes/domain/entities/tax_type_entity.dart';
import 'package:select_dashboard/features/taxes/domain/repositories/taxes_repository.dart';

class GetAllTaxTypesUseCase {
  final TaxesRepository taxesRepository;

  GetAllTaxTypesUseCase({required this.taxesRepository});

  Future<Either<Failure, List<TaxTypeEntity>>> call({required int restaurantId}) {
    return taxesRepository.getAllTaxTypes(restaurantId: restaurantId);
  }

}