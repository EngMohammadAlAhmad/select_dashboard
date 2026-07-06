import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/taxes/create_tax_rule_params.dart';
import 'package:select_dashboard/core/params/taxes/create_tax_type_params.dart';
import 'package:select_dashboard/core/params/taxes/update_tax_rule_params.dart';
import 'package:select_dashboard/core/params/taxes/update_tax_type_params.dart';
import 'package:select_dashboard/features/taxes/domain/entities/tax_rule_entity.dart';
import 'package:select_dashboard/features/taxes/domain/entities/tax_type_entity.dart';
import 'package:select_dashboard/features/taxes/domain/repositories/taxes_repository.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/create_tax_rule_use_case.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/create_tax_type_use_case.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/delete_tax_rule_use_case.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/delete_tax_type_use_case.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/get_all_tax_rules_use_case.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/get_all_tax_types_use_case.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/update_tax_rule_use_case.dart';
import 'package:select_dashboard/features/taxes/domain/usecases/update_tax_type_use_case.dart';

void main() {
  group('GetAllTaxTypesUseCase', () {
    test('returns tax types when repository succeeds', () async {
      final types = [
        const TaxTypeEntity(
          id: 1,
          name_en: 'VAT',
          name_ar: 'ضريبة',
          code: 'vat',
          tax_calculation_type: 'percentage',
          isActive: true,
        ),
      ];
      final repository = _FakeTaxesRepository(
        responseForGetAllTaxTypes: Right(types),
        responseForGetAllTaxRules: const Right([]),
        responseForCreateTaxType: const Right('created'),
        responseForCreateTaxRule: const Right('created'),
        responseForDeleteTaxType: const Right('deleted'),
        responseForDeleteTaxRule: const Right('deleted'),
        responseForUpdateTaxType: const Right('updated'),
        responseForUpdateTaxRule: const Right('updated'),
      );
      final useCase = GetAllTaxTypesUseCase(taxesRepository: repository);

      final result = await useCase.call(restaurantId: 5);

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => throw 'Expected right value').length, 1);
      expect(repository.lastTaxTypesRestaurantId, 5);
    });

    test('returns Failure when repository fails', () async {
      final failure = Failure(errMessage: 'tax types fetch failed');
      final repository = _FakeTaxesRepository(
        responseForGetAllTaxTypes: Left(failure),
        responseForGetAllTaxRules: const Right([]),
        responseForCreateTaxType: const Right('created'),
        responseForCreateTaxRule: const Right('created'),
        responseForDeleteTaxType: const Right('deleted'),
        responseForDeleteTaxRule: const Right('deleted'),
        responseForUpdateTaxType: const Right('updated'),
        responseForUpdateTaxRule: const Right('updated'),
      );
      final useCase = GetAllTaxTypesUseCase(taxesRepository: repository);

      final result = await useCase.call(restaurantId: 5);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, List<TaxTypeEntity>>(failure));
    });
  });

  group('CreateTaxTypeUseCase', () {
    test('returns success when repository succeeds', () async {
      final params = CreateTaxTypeParams(
        restaurantId: 5,
        name_ar: 'ضريبة جديدة',
        name_en: 'New Tax',
        code: 'newtax',
        taxCalculationType: 'value',
        isActive: true,
        createdBy: 1,
      );
      final repository = _FakeTaxesRepository(
        responseForGetAllTaxTypes: const Right([]),
        responseForGetAllTaxRules: const Right([]),
        responseForCreateTaxType: const Right('created'),
        responseForCreateTaxRule: const Right('created'),
        responseForDeleteTaxType: const Right('deleted'),
        responseForDeleteTaxRule: const Right('deleted'),
        responseForUpdateTaxType: const Right('updated'),
        responseForUpdateTaxRule: const Right('updated'),
      );
      final useCase = CreateTaxTypeUseCase(taxesRepository: repository);

      final result = await useCase.call(params: params);

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => throw 'Expected right value'), 'created');
      expect(repository.lastCreateTaxTypeParams, params);
    });

    test('returns Failure when repository fails', () async {
      final params = CreateTaxTypeParams(
        restaurantId: 5,
        name_ar: 'ضريبة جديدة',
        name_en: 'New Tax',
        code: 'newtax',
        taxCalculationType: 'value',
        isActive: true,
        createdBy: 1,
      );
      final failure = Failure(errMessage: 'create tax type failed');
      final repository = _FakeTaxesRepository(
        responseForGetAllTaxTypes: const Right([]),
        responseForGetAllTaxRules: const Right([]),
        responseForCreateTaxType: Left(failure),
        responseForCreateTaxRule: const Right('created'),
        responseForDeleteTaxType: const Right('deleted'),
        responseForDeleteTaxRule: const Right('deleted'),
        responseForUpdateTaxType: const Right('updated'),
        responseForUpdateTaxRule: const Right('updated'),
      );
      final useCase = CreateTaxTypeUseCase(taxesRepository: repository);

      final result = await useCase.call(params: params);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, dynamic>(failure));
    });
  });

  group('DeleteTaxTypeUseCase', () {
    test('returns success when repository succeeds', () async {
      final repository = _FakeTaxesRepository(
        responseForGetAllTaxTypes: const Right([]),
        responseForGetAllTaxRules: const Right([]),
        responseForCreateTaxType: const Right('created'),
        responseForCreateTaxRule: const Right('created'),
        responseForDeleteTaxType: const Right('deleted'),
        responseForDeleteTaxRule: const Right('deleted'),
        responseForUpdateTaxType: const Right('updated'),
        responseForUpdateTaxRule: const Right('updated'),
      );
      final useCase = DeleteTaxTypeUseCase(taxesRepository: repository);

      final result = await useCase.call(id: 1, restaurantId: 5);

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => throw 'Expected right value'), 'deleted');
      expect(repository.lastDeleteTaxTypeId, 1);
      expect(repository.lastDeleteTaxTypeRestaurantId, 5);
    });

    test('returns Failure when repository fails', () async {
      final failure = Failure(errMessage: 'delete tax type failed');
      final repository = _FakeTaxesRepository(
        responseForGetAllTaxTypes: const Right([]),
        responseForGetAllTaxRules: const Right([]),
        responseForCreateTaxType: const Right('created'),
        responseForCreateTaxRule: const Right('created'),
        responseForDeleteTaxType: Left(failure),
        responseForDeleteTaxRule: const Right('deleted'),
        responseForUpdateTaxType: const Right('updated'),
        responseForUpdateTaxRule: const Right('updated'),
      );
      final useCase = DeleteTaxTypeUseCase(taxesRepository: repository);

      final result = await useCase.call(id: 1, restaurantId: 5);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, dynamic>(failure));
    });
  });

  group('UpdateTaxTypeUseCase', () {
    test('returns success when repository succeeds', () async {
      final params = UpdateTaxTypeParams(
        id: 1,
        restaurantId: 5,
        name_ar: 'ضريبة معدلة',
        name_en: 'Updated Tax',
        isActive: false,
      );
      final repository = _FakeTaxesRepository(
        responseForGetAllTaxTypes: const Right([]),
        responseForGetAllTaxRules: const Right([]),
        responseForCreateTaxType: const Right('created'),
        responseForCreateTaxRule: const Right('created'),
        responseForDeleteTaxType: const Right('deleted'),
        responseForDeleteTaxRule: const Right('deleted'),
        responseForUpdateTaxType: const Right('updated'),
        responseForUpdateTaxRule: const Right('updated'),
      );
      final useCase = UpdateTaxTypeUseCase(taxesRepository: repository);

      final result = await useCase.call(params: params);

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => throw 'Expected right value'), 'updated');
      expect(repository.lastUpdateTaxTypeParams, params);
    });

    test('returns Failure when repository fails', () async {
      final params = UpdateTaxTypeParams(
        id: 1,
        restaurantId: 5,
        name_ar: 'ضريبة معدلة',
        name_en: 'Updated Tax',
        isActive: false,
      );
      final failure = Failure(errMessage: 'update tax type failed');
      final repository = _FakeTaxesRepository(
        responseForGetAllTaxTypes: const Right([]),
        responseForGetAllTaxRules: const Right([]),
        responseForCreateTaxType: const Right('created'),
        responseForCreateTaxRule: const Right('created'),
        responseForDeleteTaxType: const Right('deleted'),
        responseForDeleteTaxRule: const Right('deleted'),
        responseForUpdateTaxType: Left(failure),
        responseForUpdateTaxRule: const Right('updated'),
      );
      final useCase = UpdateTaxTypeUseCase(taxesRepository: repository);

      final result = await useCase.call(params: params);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, dynamic>(failure));
    });
  });

  group('GetAllTaxRulesUseCase', () {
    test('returns tax rules when repository succeeds', () async {
      final rules = [
        const TaxRuleEntity(
          id: 1,
          restaurantId: 5,
          taxTypeId: 1,
          rate: '5.0',
          categoryId: null,
          availableFrom: '2026-01-01',
          availableUntil: '2026-12-31',
          appliesToAllItems: true,
          isActive: true,
        ),
      ];
      final repository = _FakeTaxesRepository(
        responseForGetAllTaxTypes: const Right([]),
        responseForGetAllTaxRules: Right(rules),
        responseForCreateTaxType: const Right('created'),
        responseForCreateTaxRule: const Right('created'),
        responseForDeleteTaxType: const Right('deleted'),
        responseForDeleteTaxRule: const Right('deleted'),
        responseForUpdateTaxType: const Right('updated'),
        responseForUpdateTaxRule: const Right('updated'),
      );
      final useCase = GetAllTaxRulesUseCase(taxesRepository: repository);

      final result = await useCase.call(restaurantId: 5, taxTypeId: 1);

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => throw 'Expected right value').first.id, 1);
      expect(repository.lastTaxRulesRestaurantId, 5);
      expect(repository.lastTaxRulesTaxTypeId, 1);
    });

    test('returns Failure when repository fails', () async {
      final failure = Failure(errMessage: 'tax rules fetch failed');
      final repository = _FakeTaxesRepository(
        responseForGetAllTaxTypes: const Right([]),
        responseForGetAllTaxRules: Left(failure),
        responseForCreateTaxType: const Right('created'),
        responseForCreateTaxRule: const Right('created'),
        responseForDeleteTaxType: const Right('deleted'),
        responseForDeleteTaxRule: const Right('deleted'),
        responseForUpdateTaxType: const Right('updated'),
        responseForUpdateTaxRule: const Right('updated'),
      );
      final useCase = GetAllTaxRulesUseCase(taxesRepository: repository);

      final result = await useCase.call(restaurantId: 5, taxTypeId: 1);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, List<TaxRuleEntity>>(failure));
    });
  });

  group('CreateTaxRuleUseCase', () {
    test('returns success when repository succeeds', () async {
      final params = CreateTaxRuleParams(
        restaurantId: 5,
        taxTypeId: 1,
        availableFrom: '2026-01-01',
        availableUntil: '2026-12-31',
        rate: 5,
        appliesToAllItems: true,
        isActive: true,
        categoryId: null,
        createdBy: 1,
      );
      final repository = _FakeTaxesRepository(
        responseForGetAllTaxTypes: const Right([]),
        responseForGetAllTaxRules: const Right([]),
        responseForCreateTaxType: const Right('created'),
        responseForCreateTaxRule: const Right('created'),
        responseForDeleteTaxType: const Right('deleted'),
        responseForDeleteTaxRule: const Right('deleted'),
        responseForUpdateTaxType: const Right('updated'),
        responseForUpdateTaxRule: const Right('updated'),
      );
      final useCase = CreateTaxRuleUseCase(taxesRepository: repository);

      final result = await useCase.call(params: params);

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => throw 'Expected right value'), 'created');
      expect(repository.lastCreateTaxRuleParams, params);
    });

    test('returns Failure when repository fails', () async {
      final params = CreateTaxRuleParams(
        restaurantId: 5,
        taxTypeId: 1,
        availableFrom: '2026-01-01',
        availableUntil: '2026-12-31',
        rate: 5,
        appliesToAllItems: true,
        isActive: true,
        categoryId: null,
        createdBy: 1,
      );
      final failure = Failure(errMessage: 'create tax rule failed');
      final repository = _FakeTaxesRepository(
        responseForGetAllTaxTypes: const Right([]),
        responseForGetAllTaxRules: const Right([]),
        responseForCreateTaxType: const Right('created'),
        responseForCreateTaxRule: Left(failure),
        responseForDeleteTaxType: const Right('deleted'),
        responseForDeleteTaxRule: const Right('deleted'),
        responseForUpdateTaxType: const Right('updated'),
        responseForUpdateTaxRule: const Right('updated'),
      );
      final useCase = CreateTaxRuleUseCase(taxesRepository: repository);

      final result = await useCase.call(params: params);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, dynamic>(failure));
    });
  });

  group('DeleteTaxRuleUseCase', () {
    test('returns success when repository succeeds', () async {
      final repository = _FakeTaxesRepository(
        responseForGetAllTaxTypes: const Right([]),
        responseForGetAllTaxRules: const Right([]),
        responseForCreateTaxType: const Right('created'),
        responseForCreateTaxRule: const Right('created'),
        responseForDeleteTaxType: const Right('deleted'),
        responseForDeleteTaxRule: const Right('deleted'),
        responseForUpdateTaxType: const Right('updated'),
        responseForUpdateTaxRule: const Right('updated'),
      );
      final useCase = DeleteTaxRuleUseCase(taxesRepository: repository);

      final result = await useCase.call(id: 1);

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => throw 'Expected right value'), 'deleted');
      expect(repository.lastDeleteTaxRuleId, 1);
    });

    test('returns Failure when repository fails', () async {
      final failure = Failure(errMessage: 'delete tax rule failed');
      final repository = _FakeTaxesRepository(
        responseForGetAllTaxTypes: const Right([]),
        responseForGetAllTaxRules: const Right([]),
        responseForCreateTaxType: const Right('created'),
        responseForCreateTaxRule: const Right('created'),
        responseForDeleteTaxType: const Right('deleted'),
        responseForDeleteTaxRule: Left(failure),
        responseForUpdateTaxType: const Right('updated'),
        responseForUpdateTaxRule: const Right('updated'),
      );
      final useCase = DeleteTaxRuleUseCase(taxesRepository: repository);

      final result = await useCase.call(id: 1);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, dynamic>(failure));
    });
  });

  group('UpdateTaxRuleUseCase', () {
    test('returns success when repository succeeds', () async {
      final params = UpdateTaxRuleParams(
        id: 1,
        taxTypeId: 1,
        availableFrom: '2026-01-01',
        availableUntil: '2026-12-31',
        rate: 5,
        isActive: false,
      );
      final repository = _FakeTaxesRepository(
        responseForGetAllTaxTypes: const Right([]),
        responseForGetAllTaxRules: const Right([]),
        responseForCreateTaxType: const Right('created'),
        responseForCreateTaxRule: const Right('created'),
        responseForDeleteTaxType: const Right('deleted'),
        responseForDeleteTaxRule: const Right('deleted'),
        responseForUpdateTaxType: const Right('updated'),
        responseForUpdateTaxRule: const Right('updated'),
      );
      final useCase = UpdateTaxRuleUseCase(taxesRepository: repository);

      final result = await useCase.call(params: params);

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => throw 'Expected right value'), 'updated');
      expect(repository.lastUpdateTaxRuleParams, params);
    });

    test('returns Failure when repository fails', () async {
      final params = UpdateTaxRuleParams(
        id: 1,
        taxTypeId: 1,
        availableFrom: '2026-01-01',
        availableUntil: '2026-12-31',
        rate: 5,
        isActive: false,
      );
      final failure = Failure(errMessage: 'update tax rule failed');
      final repository = _FakeTaxesRepository(
        responseForGetAllTaxTypes: const Right([]),
        responseForGetAllTaxRules: const Right([]),
        responseForCreateTaxType: const Right('created'),
        responseForCreateTaxRule: const Right('created'),
        responseForDeleteTaxType: const Right('deleted'),
        responseForDeleteTaxRule: const Right('deleted'),
        responseForUpdateTaxType: const Right('updated'),
        responseForUpdateTaxRule: Left(failure),
      );
      final useCase = UpdateTaxRuleUseCase(taxesRepository: repository);

      final result = await useCase.call(params: params);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, dynamic>(failure));
      expect(repository.lastUpdateTaxRuleParams, params);
    });
  });
}

class _FakeTaxesRepository implements TaxesRepository {
  _FakeTaxesRepository({
    required this.responseForGetAllTaxTypes,
    required this.responseForGetAllTaxRules,
    required this.responseForCreateTaxType,
    required this.responseForCreateTaxRule,
    required this.responseForDeleteTaxType,
    required this.responseForDeleteTaxRule,
    required this.responseForUpdateTaxType,
    required this.responseForUpdateTaxRule,
  });

  final Either<Failure, List<TaxTypeEntity>> responseForGetAllTaxTypes;
  final Either<Failure, List<TaxRuleEntity>> responseForGetAllTaxRules;
  final Either<Failure, dynamic> responseForCreateTaxType;
  final Either<Failure, dynamic> responseForCreateTaxRule;
  final Either<Failure, dynamic> responseForDeleteTaxType;
  final Either<Failure, dynamic> responseForDeleteTaxRule;
  final Either<Failure, dynamic> responseForUpdateTaxType;
  final Either<Failure, dynamic> responseForUpdateTaxRule;

  int? lastTaxTypesRestaurantId;
  CreateTaxTypeParams? lastCreateTaxTypeParams;
  int? lastDeleteTaxTypeId;
  int? lastDeleteTaxTypeRestaurantId;
  UpdateTaxTypeParams? lastUpdateTaxTypeParams;
  int? lastTaxRulesRestaurantId;
  int? lastTaxRulesTaxTypeId;
  CreateTaxRuleParams? lastCreateTaxRuleParams;
  int? lastDeleteTaxRuleId;
  UpdateTaxRuleParams? lastUpdateTaxRuleParams;

  @override
  Future<Either<Failure, dynamic>> createTaxRule({
    required CreateTaxRuleParams params,
  }) async {
    lastCreateTaxRuleParams = params;
    return responseForCreateTaxRule;
  }

  @override
  Future<Either<Failure, dynamic>> createTaxType({
    required CreateTaxTypeParams params,
  }) async {
    lastCreateTaxTypeParams = params;
    return responseForCreateTaxType;
  }

  @override
  Future<Either<Failure, dynamic>> deleteTaxRule({required int id}) async {
    lastDeleteTaxRuleId = id;
    return responseForDeleteTaxRule;
  }

  @override
  Future<Either<Failure, dynamic>> deleteTaxType({
    required int id,
    required int restaurantId,
  }) async {
    lastDeleteTaxTypeId = id;
    lastDeleteTaxTypeRestaurantId = restaurantId;
    return responseForDeleteTaxType;
  }

  @override
  Future<Either<Failure, List<TaxRuleEntity>>> getAllTaxRules({
    required int restaurantId,
    required int taxTypeId,
  }) async {
    lastTaxRulesRestaurantId = restaurantId;
    lastTaxRulesTaxTypeId = taxTypeId;
    return responseForGetAllTaxRules;
  }

  @override
  Future<Either<Failure, List<TaxTypeEntity>>> getAllTaxTypes({
    required int restaurantId,
  }) async {
    lastTaxTypesRestaurantId = restaurantId;
    return responseForGetAllTaxTypes;
  }

  @override
  Future<Either<Failure, dynamic>> updateTaxRule({
    required UpdateTaxRuleParams params,
  }) async {
    lastUpdateTaxRuleParams = params;
    return responseForUpdateTaxRule;
  }

  @override
  Future<Either<Failure, dynamic>> updateTaxType({
    required UpdateTaxTypeParams params,
  }) async {
    lastUpdateTaxTypeParams = params;
    return responseForUpdateTaxType;
  }
}
