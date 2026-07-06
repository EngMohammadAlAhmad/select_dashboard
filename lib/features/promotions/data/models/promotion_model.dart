
import 'package:select_dashboard/features/promotions/domain/entities/promotion_entity.dart';

class PromotionModel extends PromotionEntity {
  const PromotionModel({
    required super.id,
    required super.name_ar,
    required super.name_en,
    required super.discount_type,
    required super.discount_value,
    required super.min_quantity,
    required super.free_quantity,
    required super.image,
    required super.isActive,
    required super.available_from,
    required super.available_until,
    required super.description_en,
    required super.description_ar,
    required super.target_name,
  });

  factory PromotionModel.fromJson(Map<String, dynamic> json) {
    return PromotionModel(
      id: json['id'] ?? 0,
      name_ar: json['name_ar'] ?? '',
      name_en: json['name_en'] ?? '',
      discount_type: json['Discount_type'] ?? 0,
      discount_value: json['discount_value'] ?? '',
      min_quantity: json['min_quantity'] ?? 0,
      free_quantity: json['free_quantity'] ?? 0,
      image: json['image'] ?? '',
      isActive: json['is_active'] ?? false,
      available_from: json['available_from'] ?? '',
      available_until: json['available_until'] ?? '',
      description_en: json['description_en'] ?? '',
      description_ar: json['description_ar'] ?? '',
      target_name: json['target_name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_ar': name_ar,
      'name_en': name_en,
      'Discount_type': discount_type,
      'discount_value': discount_value,
      'min_quantity': min_quantity,
      'free_quantity': free_quantity,
      'image': image,
      'is_active': isActive,
      'available_from': available_from,
      'available_until': available_until,
      'description_en': description_en,
      'description_ar': description_ar,
      'target_name': target_name,
    };
  }
}
