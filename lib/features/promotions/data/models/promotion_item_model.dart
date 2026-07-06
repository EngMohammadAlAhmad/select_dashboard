import 'package:select_dashboard/features/promotions/domain/entities/promotion_item_entity.dart';

class PromotionItemModel extends PromotionItemEntity {
  const PromotionItemModel({
    required super.id,
    required super.promotionId,
    required super.menuItemId,
    required super.menuItem,
    required super.promotion,
  });

  factory PromotionItemModel.fromJson(Map<String, dynamic> json) {
    return PromotionItemModel(
      id: json['id'],
      promotionId: json['promotion_id'],
      menuItemId: json['menu_item_id'],
      menuItem: MenuItemModel.fromJson(json['menu_item']),
      promotion: PromotionSimpleModel.fromJson(json['promotion']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'promotion_id': promotionId,
      'menu_item_id': menuItemId,
      'menu_item': (menuItem as MenuItemModel).toJson(),
      'promotion': (promotion as PromotionSimpleModel).toJson(),
    };
  }
}

class MenuItemModel extends MenuItemEntity {
  const MenuItemModel({
    required super.id,
    required super.nameAr,
    required super.nameEn,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      id: json['id'],
      nameAr: json['name_ar'] ?? '',
      nameEn: json['name_en'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_ar': nameAr,
      'name_en': nameEn,
    };
  }
}

class PromotionSimpleModel extends PromotionSimpleEntity {
  const PromotionSimpleModel({
    required super.id,
    required super.nameAr,
    required super.nameEn,
  });

  factory PromotionSimpleModel.fromJson(Map<String, dynamic> json) {
    return PromotionSimpleModel(
      id: json['id'],
      nameAr: json['name_ar'] ?? '',
      nameEn: json['name_en'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_ar': nameAr,
      'name_en': nameEn,
    };
  }
}