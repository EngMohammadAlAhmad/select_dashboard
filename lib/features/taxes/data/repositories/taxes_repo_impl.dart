import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/taxes/create_tax_rule_params.dart';
import 'package:select_dashboard/core/params/taxes/create_tax_type_params.dart';
import 'package:select_dashboard/core/params/taxes/update_tax_rule_params.dart';
import 'package:select_dashboard/core/params/taxes/update_tax_type_params.dart';
import 'package:select_dashboard/core/utils/handle_repository_call.dart';
import 'package:select_dashboard/features/taxes/data/datasources/taxes_remote_datasource.dart';
import 'package:select_dashboard/features/taxes/domain/entities/tax_rule_entity.dart';
import 'package:select_dashboard/features/taxes/domain/entities/tax_type_entity.dart';
import 'package:select_dashboard/features/taxes/domain/repositories/taxes_repository.dart';

class TaxesRepositoryImpl extends TaxesRepository {
  final TaxesRemoteDatasource taxesRemoteDatasource;

  TaxesRepositoryImpl({required this.taxesRemoteDatasource});

  @override
  Future<Either<Failure, List<TaxTypeEntity>>> getAllTaxTypes({required int restaurantId,}) async {
    return handleRepositoryCall(() => taxesRemoteDatasource.getAllTaxTypes(restaurantId: restaurantId),);
  }

  @override
  Future<Either<Failure, dynamic>> createTaxType({required CreateTaxTypeParams params,}) async {
    return handleRepositoryCall(() => taxesRemoteDatasource.createTaxType(params: params),);
  }

  @override
  Future<Either<Failure, dynamic>> deleteTaxType({required int id, required int restaurantId,}) async {
    return handleRepositoryCall(() => taxesRemoteDatasource.deleteTaxType(id: id),);
  }

  @override
  Future<Either<Failure, dynamic>> updateTaxType({required UpdateTaxTypeParams params,}) async {
    return handleRepositoryCall(() => taxesRemoteDatasource.updateTaxType(params: params),);
  }

  @override
  Future<Either<Failure, List<TaxRuleEntity>>> getAllTaxRules({required int restaurantId, required int taxTypeId,}) async {
    return handleRepositoryCall(() => taxesRemoteDatasource.getAllTaxRules(restaurantId: restaurantId, taxTypeId: taxTypeId,),);
  }

  @override
  Future<Either<Failure, dynamic>> createTaxRule({required CreateTaxRuleParams params,}) async {
    return handleRepositoryCall(() => taxesRemoteDatasource.createTaxRule(params: params),);
  }

  @override
  Future<Either<Failure, dynamic>> deleteTaxRule({required int id,}) async {
    return handleRepositoryCall(() => taxesRemoteDatasource.deleteTaxRule(id: id),);
  }

  @override
  Future<Either<Failure, dynamic>> updateTaxRule({required UpdateTaxRuleParams params,}) async {
    return handleRepositoryCall(() => taxesRemoteDatasource.updateTaxRule(params: params),);
  }
}