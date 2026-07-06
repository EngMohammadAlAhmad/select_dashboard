import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/promotions/add_promotion_params.dart';
import 'package:select_dashboard/features/promotions/domain/entities/promotion_entity.dart';

abstract class PromotionsRepository {

  Future<Either<Failure, List<PromotionEntity>>> getPromotions({required int restaurantId, required int pageNumber});
  Future<Either<Failure, dynamic>> togglePromotionStatus({required int promotionId, required bool isActive});
  Future<Either<Failure, dynamic>> addPromotion({required AddPromotionParams params});
  Future<Either<Failure, dynamic>> deletePromotion({required int promotionId});
  Future<Either<Failure, dynamic>> getPromotionItems({required int promotionId});
}