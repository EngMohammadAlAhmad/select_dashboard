import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/taxes/domain/entities/tax_rule_entity.dart';
import 'package:select_dashboard/features/taxes/domain/repositories/taxes_repository.dart';

class GetAllTaxRulesUseCase {
  final TaxesRepository taxesRepository;

  GetAllTaxRulesUseCase({required this.taxesRepository});

  Future<Either<Failure, List<TaxRuleEntity>>> call({required int restaurantId, required int taxTypeId}) {
    return taxesRepository.getAllTaxRules(restaurantId: restaurantId, taxTypeId: taxTypeId);
  }

}