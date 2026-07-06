part of 'promotions_bloc.dart';

sealed class PromotionsEvent extends Equatable {
  const PromotionsEvent();
}

class GetPromotionsEvent extends PromotionsEvent{
  final int restaurantId;
  final int pageNumber;

  const GetPromotionsEvent({required this.restaurantId, required this.pageNumber});

  @override
  List<Object?> get props => [restaurantId, pageNumber];
}

class TogglePromotionStatusEvent extends PromotionsEvent{
  final int promotionId;
  final bool isActive;
  final int restaurantId;

  const TogglePromotionStatusEvent({required this.promotionId, required this.isActive, required this.restaurantId});

  @override
  List<Object?> get props => [promotionId, isActive, restaurantId];
}

class AddPromotionEvent extends PromotionsEvent{
  final AddPromotionParams params;
  final int restaurantId;

  const AddPromotionEvent({required this.params, required this.restaurantId});

  @override
  List<Object?> get props => [params, restaurantId];
}

class DeletePromotionEvent extends PromotionsEvent{
  final int promotionId;
  final int restaurantId;

  const DeletePromotionEvent({required this.promotionId, required this.restaurantId});

  @override
  List<Object?> get props => [promotionId, restaurantId];
}

class GetPromotionItemsEvent extends PromotionsEvent{
  final int promotionId;

  const GetPromotionItemsEvent({required this.promotionId});

  @override
  List<Object?> get props => [promotionId];
}