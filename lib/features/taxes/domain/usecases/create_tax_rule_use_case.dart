import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/taxes/create_tax_rule_params.dart';
import 'package:select_dashboard/features/taxes/domain/repositories/taxes_repository.dart';

class CreateTaxRuleUseCase {
  final TaxesRepository taxesRepository;

  CreateTaxRuleUseCase({required this.taxesRepository});

  Future<Either<Failure, dynamic>> call({required CreateTaxRuleParams params}) {
    return taxesRepository.createTaxRule(params: params);
  }

}