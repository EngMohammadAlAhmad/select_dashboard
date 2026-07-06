import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/taxes/create_tax_type_params.dart';
import 'package:select_dashboard/features/taxes/domain/repositories/taxes_repository.dart';

class CreateTaxTypeUseCase {
  final TaxesRepository taxesRepository;

  CreateTaxTypeUseCase({required this.taxesRepository});

  Future<Either<Failure, dynamic>> call({required CreateTaxTypeParams params}) {
    return taxesRepository.createTaxType(params: params);
  }

}