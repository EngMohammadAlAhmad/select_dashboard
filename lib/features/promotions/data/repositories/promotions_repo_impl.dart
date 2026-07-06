import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/promotions/add_promotion_params.dart';
import 'package:select_dashboard/core/utils/handle_repository_call.dart';
import 'package:select_dashboard/features/promotions/data/datasources/promotions_datasource.dart';
import 'package:select_dashboard/features/promotions/domain/entities/promotion_entity.dart';
import 'package:select_dashboard/features/promotions/domain/repositories/promotions_repository.dart';

class PromotionsRepositoryImpl extends PromotionsRepository {
  final PromotionsDatasource promotionsDatasource;

  PromotionsRepositoryImpl({required this.promotionsDatasource});

  @override
  Future<Either<Failure, List<PromotionEntity>>> getPromotions({
    required int restaurantId,
    required int pageNumber,
  }) async {
    return handleRepositoryCall(() => promotionsDatasource.getPromotions(
      restaurantId: restaurantId,
      pageNumber: pageNumber,
    ));
  }

  @override
  Future<Either<Failure, dynamic>> togglePromotionStatus({required int promotionId, required bool isActive}) async {
    return handleRepositoryCall(() => promotionsDatasource.togglePromotionStatus(
      promotionId: promotionId,
      isActive: isActive,
    ));
  }

  @override
  Future<Either<Failure, dynamic>> addPromotion({required AddPromotionParams params}) async {
    return handleRepositoryCall(() => promotionsDatasource.addPromotion(params: params));
  }

  @override
  Future<Either<Failure, dynamic>> deletePromotion({required int promotionId}) async {
    return handleRepositoryCall(() => promotionsDatasource.deletePromotion(promotionId: promotionId));
  }

  @override
  Future<Either<Failure, dynamic>> getPromotionItems({required int promotionId}) async {
    return handleRepositoryCall(() => promotionsDatasource.getPromotionItems(promotionId: promotionId));
  }
}