import 'package:equatable/equatable.dart';

class MenuItemEntity extends Equatable {
  final int id;
  final String nameAr;
  final String nameEn;

  const MenuItemEntity({
    required this.id,
    required this.nameAr,
    required this.nameEn,
  });

  @override
  List<Object?> get props => [
    id,
    nameAr,
    nameEn,
  ];
}

class PromotionSimpleEntity extends Equatable {
  final int id;
  final String nameAr;
  final String nameEn;

  const PromotionSimpleEntity({
    required this.id,
    required this.nameAr,
    required this.nameEn,
  });

  @override
  List<Object?> get props => [
    id,
    nameAr,
    nameEn,
  ];
}

class PromotionItemEntity extends Equatable {
  final int id;
  final int promotionId;
  final int menuItemId;
  final MenuItemEntity menuItem;
  final PromotionSimpleEntity promotion;

  const PromotionItemEntity({
    required this.id,
    required this.promotionId,
    required this.menuItemId,
    required this.menuItem,
    required this.promotion,
  });

  @override
  List<Object?> get props => [
    id,
    promotionId,
    menuItemId,
    menuItem,
    promotion,
  ];
}