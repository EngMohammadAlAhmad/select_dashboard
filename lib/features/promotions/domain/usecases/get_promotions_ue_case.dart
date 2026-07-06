import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/promotions/domain/entities/promotion_entity.dart';
import 'package:select_dashboard/features/promotions/domain/repositories/promotions_repository.dart';

class GetPromotionsUeCase {
  final PromotionsRepository promotionsRepository;

  GetPromotionsUeCase({required this.promotionsRepository});

  Future<Either<Failure, List<PromotionEntity>>> call({
    required int restaurantId,
    required int pageNumber,
  }) {
    return promotionsRepository.getPromotions(
      restaurantId: restaurantId,
      pageNumber: pageNumber,
    );
  }

}