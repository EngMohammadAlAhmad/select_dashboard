import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/promotions/domain/repositories/promotions_repository.dart';

class DeletePromotionUseCase {
  final PromotionsRepository promotionsRepository;

  DeletePromotionUseCase({required this.promotionsRepository});

  Future<Either<Failure, dynamic>> call({required int promotionId}) {
    return promotionsRepository.deletePromotion(promotionId: promotionId);
  }

}
