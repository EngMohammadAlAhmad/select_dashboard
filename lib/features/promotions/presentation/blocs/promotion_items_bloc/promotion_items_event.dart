part of 'promotion_items_bloc.dart';

sealed class PromotionItemsEvent extends Equatable {
  const PromotionItemsEvent();
}


class GetPromotionItemsEvent extends PromotionItemsEvent{
  final int promotionId;

  const GetPromotionItemsEvent({required this.promotionId});

  @override
  List<Object?> get props => [promotionId];
}