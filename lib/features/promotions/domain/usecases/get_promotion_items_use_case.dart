import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/promotions/domain/repositories/promotions_repository.dart';

class GetPromotionItemsUseCase {
  final PromotionsRepository promotionsRepository;

  GetPromotionItemsUseCase({required this.promotionsRepository});

  Future<Either<Failure, dynamic>> call({required int promotionId}) {
    return promotionsRepository.getPromotionItems(promotionId: promotionId);
  }

}