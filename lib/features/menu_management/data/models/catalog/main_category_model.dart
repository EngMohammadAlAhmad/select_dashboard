
import 'package:select_dashboard/features/menu_management/domain/entities/catalog/main_category_entity.dart';

class MainCategoryModel extends MainCategoryEntity {
  const MainCategoryModel({super.id, super.parentId, required super.name, required super.itemsCount, required super.image, required super.isActive});

  factory MainCategoryModel.fromJson(Map<String, dynamic> json) {
    return MainCategoryModel(
      id: json['id'] ?? 0,
      parentId: json['parent_id'],
      name: json['name'] ?? '',
      itemsCount: json['items_count'] ?? 0,
      image: json['image'] ?? '',
      isActive: json['is_active'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'parent_id': parentId,
      'name': name,
      'items_count': itemsCount,
      'image': image,
      'is_active': isActive,
    };
  }

}