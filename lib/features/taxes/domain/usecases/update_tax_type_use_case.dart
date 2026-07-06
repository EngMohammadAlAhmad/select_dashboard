import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/taxes/update_tax_type_params.dart';
import 'package:select_dashboard/features/taxes/domain/repositories/taxes_repository.dart';

class UpdateTaxTypeUseCase {
  final TaxesRepository taxesRepository;

  UpdateTaxTypeUseCase({required this.taxesRepository});

  Future<Either<Failure, dynamic>> call({required UpdateTaxTypeParams params}) {
    return taxesRepository.updateTaxType(params: params);
  }

}