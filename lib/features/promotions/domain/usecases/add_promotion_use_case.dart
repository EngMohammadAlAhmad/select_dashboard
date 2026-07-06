import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/promotions/add_promotion_params.dart';
import 'package:select_dashboard/features/promotions/domain/repositories/promotions_repository.dart';

class AddPromotionUseCase {
  final PromotionsRepository promotionsRepository;

  AddPromotionUseCase({required this.promotionsRepository});

  Future<Either<Failure, dynamic>> call({required AddPromotionParams params}) {
    return promotionsRepository.addPromotion(params: params);
  }

}
