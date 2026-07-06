import 'package:select_dashboard/features/menu_management/domain/entities/modifiers/modifier_entity.dart';

class ModifierModel extends ModifierEntity {
  const ModifierModel({
    required super.id,
    required super.groupId,
    required super.restaurantId,
    required super.nameAr,
    required super.nameEn,
    required super.groupNameAr,
    required super.groupNameEn,
    required super.price,
    required super.isActive,
  });

  factory ModifierModel.fromJson(Map<String, dynamic> json) {
    return ModifierModel(
      id: json['id'] ?? 0,
      groupId: json['group_id'] ?? 0,
      restaurantId: json['restaurant_id'] ?? 0,
      nameAr: json['name_ar'] ?? '',
      nameEn: json['name_en'] ?? '',
      groupNameAr: json['group_name_ar'] ?? '',
      groupNameEn: json['group_name_en'] ?? '',
      price: json['price'] ?? '',
      isActive: json['is_active'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'group_id': groupId,
      'restaurant_id': restaurantId,
      'name_ar': nameAr,
      'name_en': nameEn,
      'group_name_ar': groupNameAr,
      'group_name_en': groupNameEn,
      'price': price,
      'is_active': isActive,
    };
  }

}