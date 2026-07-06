import 'package:select_dashboard/features/menu_management/domain/entities/catalog/item_entity.dart';

class ItemModel extends ItemEntity {
  const ItemModel({
    required super.id,
    required super.nameAr,
    required super.nameEn,
    required super.price,
    required super.descriptionAr,
    required super.descriptionEn,
    required super.image,
    required super.isActive,
  });

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    return ItemModel(
      id: json['id'] ?? 0,
      nameAr: json['name_ar'] ?? '',
      nameEn: json['name_en'] ?? '',
      price: json['price'] ?? '',
      descriptionAr: json['description_ar'] ?? '',
      descriptionEn: json['description_en'] ?? '',
      image: json['image'] ?? '',
      isActive: json['is_active'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name_ar': nameAr,
      'name_en': nameEn,
      'price': price,
      'description_ar': descriptionAr,
      'description_en': descriptionEn,
      'image': image,
      'is_active': isActive,
    };
  }

}