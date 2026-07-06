import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/taxes/create_tax_rule_params.dart';
import 'package:select_dashboard/core/params/taxes/create_tax_type_params.dart';
import 'package:select_dashboard/core/params/taxes/update_tax_rule_params.dart';
import 'package:select_dashboard/core/params/taxes/update_tax_type_params.dart';
import 'package:select_dashboard/features/taxes/domain/entities/tax_rule_entity.dart';
import 'package:select_dashboard/features/taxes/domain/entities/tax_type_entity.dart';

abstract class TaxesRepository {

  Future<Either<Failure, List<TaxTypeEntity>>> getAllTaxTypes({required int restaurantId});
  Future<Either<Failure, dynamic>> createTaxType({required CreateTaxTypeParams params});
  Future<Either<Failure, dynamic>> deleteTaxType({required int id, required int restaurantId});
  Future<Either<Failure, dynamic>> updateTaxType({required UpdateTaxTypeParams params});
  Future<Either<Failure, List<TaxRuleEntity>>> getAllTaxRules({required int restaurantId, required int taxTypeId});
  Future<Either<Failure, dynamic>> createTaxRule({required CreateTaxRuleParams params});
  Future<Either<Failure, dynamic>> deleteTaxRule({required int id});
  Future<Either<Failure, dynamic>> updateTaxRule({required  UpdateTaxRuleParams params});

}
