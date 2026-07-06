import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/taxes/update_tax_rule_params.dart';
import 'package:select_dashboard/features/taxes/domain/repositories/taxes_repository.dart';

class UpdateTaxRuleUseCase {
  final TaxesRepository taxesRepository;

  UpdateTaxRuleUseCase({required this.taxesRepository});

  Future<Either<Failure, dynamic>> call({required UpdateTaxRuleParams params}) {
    return taxesRepository.updateTaxRule(params: params);
  }

}