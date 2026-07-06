import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/promotions/domain/repositories/promotions_repository.dart';

class TogglePromotionStatusUseCase {
  final PromotionsRepository promotionsRepository;

  TogglePromotionStatusUseCase({required this.promotionsRepository});

  Future<Either<Failure, dynamic>> call({required int promotionId, required bool isActive}) {
    return promotionsRepository.togglePromotionStatus(promotionId: promotionId, isActive: isActive);
  }

}