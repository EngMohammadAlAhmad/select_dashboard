import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/promotions/add_promotion_params.dart';
import 'package:select_dashboard/features/promotions/domain/entities/promotion_entity.dart';
import 'package:select_dashboard/features/promotions/domain/repositories/promotions_repository.dart';
import 'package:select_dashboard/features/promotions/domain/usecases/add_promotion_use_case.dart';
import 'package:select_dashboard/features/promotions/domain/usecases/delete_promotion_use_case.dart';
import 'package:select_dashboard/features/promotions/domain/usecases/get_promotions_ue_case.dart';
import 'package:select_dashboard/features/promotions/domain/usecases/toggle_promotion_status_use_case.dart';

void main() {
  group('GetPromotionsUeCase', () {
    test('returns promotions list when repository succeeds', () async {
      final promotions = [
        const PromotionEntity(
          id: 1,
          name_ar: 'عرض',
          name_en: 'Offer',
          discount_type: 1,
          discount_value: '10',
          min_quantity: 1,
          free_quantity: 0,
          image: null,
          isActive: true,
          available_from: '2026-01-01',
          available_until: '2026-02-01',
          description_en: 'Promo',
          description_ar: 'عرض',
          target_name: 'All',
        ),
      ];
      final repository = _FakePromotionsRepository(
        responseForGetPromotions: Right(promotions),
        responseForTogglePromotionStatus: const Right('ok'),
        responseForAddPromotion: const Right('created'),
        responseForDeletePromotion: const Right('deleted'),
      );
      final useCase = GetPromotionsUeCase(promotionsRepository: repository);

      final result = await useCase.call(restaurantId: 10, pageNumber: 1);

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => throw 'Expected right value').length, 1);
      expect(repository.lastRestaurantId, 10);
      expect(repository.lastPageNumber, 1);
    });

    test('returns Failure when repository fails', () async {
      final failure = Failure(errMessage: 'fetch promotions failed');
      final repository = _FakePromotionsRepository(
        responseForGetPromotions: Left(failure),
        responseForTogglePromotionStatus: const Right('ok'),
        responseForAddPromotion: const Right('created'),
        responseForDeletePromotion: const Right('deleted'),
      );
      final useCase = GetPromotionsUeCase(promotionsRepository: repository);

      final result = await useCase.call(restaurantId: 10, pageNumber: 1);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, List<PromotionEntity>>(failure));
    });
  });

  group('TogglePromotionStatusUseCase', () {
    test('returns success when repository succeeds', () async {
      final repository = _FakePromotionsRepository(
        responseForGetPromotions: const Right([]),
        responseForTogglePromotionStatus: const Right('status updated'),
        responseForAddPromotion: const Right('created'),
        responseForDeletePromotion: const Right('deleted'),
      );
      final useCase = TogglePromotionStatusUseCase(
        promotionsRepository: repository,
      );

      final result = await useCase.call(promotionId: 5, isActive: false);

      expect(result.isRight(), isTrue);
      expect(
        result.getOrElse(() => throw 'Expected right value'),
        'status updated',
      );
      expect(repository.lastTogglePromotionId, 5);
      expect(repository.lastPromotionIsActive, false);
    });

    test('returns Failure when repository fails', () async {
      final failure = Failure(errMessage: 'toggle failed');
      final repository = _FakePromotionsRepository(
        responseForGetPromotions: const Right([]),
        responseForTogglePromotionStatus: Left(failure),
        responseForAddPromotion: const Right('created'),
        responseForDeletePromotion: const Right('deleted'),
      );
      final useCase = TogglePromotionStatusUseCase(
        promotionsRepository: repository,
      );

      final result = await useCase.call(promotionId: 5, isActive: false);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, dynamic>(failure));
    });
  });

  group('AddPromotionUseCase', () {
    test('returns success when repository succeeds', () async {
      final params = AddPromotionParams(
        restaurantId: 10,
        nameEn: 'Offer',
        nameAr: 'عرض',
        descriptionEn: 'Description',
        descriptionAr: 'وصف',
        availableFrom: '2026-01-01',
        availableUntil: '2026-02-01',
        discountValue: 10.0,
        discountType: 1,
        image: 'image.png',
        linkedItems: const LinkedItems(fullCategories: [1], specificItems: [2]),
      );
      final repository = _FakePromotionsRepository(
        responseForGetPromotions: const Right([]),
        responseForTogglePromotionStatus: const Right('status updated'),
        responseForAddPromotion: const Right('created'),
        responseForDeletePromotion: const Right('deleted'),
      );
      final useCase = AddPromotionUseCase(promotionsRepository: repository);

      final result = await useCase.call(params: params);

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => throw 'Expected right value'), 'created');
      expect(repository.lastAddPromotionParams, params);
    });

    test('returns Failure when repository fails', () async {
      final params = AddPromotionParams(
        restaurantId: 10,
        nameEn: 'Offer',
        nameAr: 'عرض',
        descriptionEn: 'Description',
        descriptionAr: 'وصف',
        availableFrom: '2026-01-01',
        availableUntil: '2026-02-01',
        discountValue: 10.0,
        discountType: 1,
        image: 'image.png',
        linkedItems: const LinkedItems(fullCategories: [1], specificItems: [2]),
      );
      final failure = Failure(errMessage: 'add promotion failed');
      final repository = _FakePromotionsRepository(
        responseForGetPromotions: const Right([]),
        responseForTogglePromotionStatus: const Right('status updated'),
        responseForAddPromotion: Left(failure),
        responseForDeletePromotion: const Right('deleted'),
      );
      final useCase = AddPromotionUseCase(promotionsRepository: repository);

      final result = await useCase.call(params: params);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, dynamic>(failure));
      expect(repository.lastAddPromotionParams, params);
    });
  });

  group('DeletePromotionUseCase', () {
    test('returns success when repository succeeds', () async {
      final repository = _FakePromotionsRepository(
        responseForGetPromotions: const Right([]),
        responseForTogglePromotionStatus: const Right('status updated'),
        responseForAddPromotion: const Right('created'),
        responseForDeletePromotion: const Right('deleted'),
      );
      final useCase = DeletePromotionUseCase(promotionsRepository: repository);

      final result = await useCase.call(promotionId: 7);

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => throw 'Expected right value'), 'deleted');
      expect(repository.lastDeletePromotionId, 7);
    });

    test('returns Failure when repository fails', () async {
      final failure = Failure(errMessage: 'delete failed');
      final repository = _FakePromotionsRepository(
        responseForGetPromotions: const Right([]),
        responseForTogglePromotionStatus: const Right('status updated'),
        responseForAddPromotion: const Right('created'),
        responseForDeletePromotion: Left(failure),
      );
      final useCase = DeletePromotionUseCase(promotionsRepository: repository);

      final result = await useCase.call(promotionId: 7);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, dynamic>(failure));
    });
  });
}

class _FakePromotionsRepository implements PromotionsRepository {
  _FakePromotionsRepository({
    required this.responseForGetPromotions,
    required this.responseForTogglePromotionStatus,
    required this.responseForAddPromotion,
    required this.responseForDeletePromotion,
  });

  final Either<Failure, List<PromotionEntity>> responseForGetPromotions;
  final Either<Failure, dynamic> responseForTogglePromotionStatus;
  final Either<Failure, dynamic> responseForAddPromotion;
  final Either<Failure, dynamic> responseForDeletePromotion;

  int? lastRestaurantId;
  int? lastPageNumber;
  int? lastTogglePromotionId;
  bool? lastPromotionIsActive;
  AddPromotionParams? lastAddPromotionParams;
  int? lastDeletePromotionId;

  @override
  Future<Either<Failure, dynamic>> addPromotion({
    required AddPromotionParams params,
  }) async {
    lastAddPromotionParams = params;
    return responseForAddPromotion;
  }

  @override
  Future<Either<Failure, dynamic>> deletePromotion({
    required int promotionId,
  }) async {
    lastDeletePromotionId = promotionId;
    return responseForDeletePromotion;
  }

  @override
  Future<Either<Failure, List<PromotionEntity>>> getPromotions({
    required int restaurantId,
    required int pageNumber,
  }) async {
    lastRestaurantId = restaurantId;
    lastPageNumber = pageNumber;
    return responseForGetPromotions;
  }

  @override
  Future<Either<Failure, dynamic>> togglePromotionStatus({
    required int promotionId,
    required bool isActive,
  }) async {
    lastTogglePromotionId = promotionId;
    lastPromotionIsActive = isActive;
    return responseForTogglePromotionStatus;
  }

  @override
  Future<Either<Failure, dynamic>> getPromotionItems({
    required int promotionId,
  }) async {
    throw UnimplementedError();
  }
}
