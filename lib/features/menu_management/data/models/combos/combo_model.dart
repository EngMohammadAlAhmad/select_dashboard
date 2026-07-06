import 'package:select_dashboard/features/menu_management/domain/entities/combos/combo_entity.dart';

class ComboModel extends ComboEntity {
  const ComboModel({
    required super.id,
    required super.restaurantId,
    required super.name_ar,
    required super.name_en,
    required super.price,
    required super.image,
    required super.isActive,
    required super.description_en,
    required super.description_ar,
    required super.createdAt,
    required super.comboSteps,
  });

  factory ComboModel.fromJson(Map<String, dynamic> json) {
    return ComboModel(
      id: json['id'] ?? 0,
      restaurantId: json['restaurant_id'] ?? 0,
      name_ar: json['name_ar'] ?? '',
      name_en: json['name_en'] ?? '',
      price: json['price']?.toString() ?? '',
      image: json['image'],
      isActive: json['is_active'] ?? false,
      description_en: json['description_en'],
      description_ar: json['description_ar'],
      createdAt: json['created_at'] ?? '',
      comboSteps: (json['combo_steps'] as List<dynamic>?)
          ?.map((e) => ComboStepModel.fromJson(e))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurant_id': restaurantId,
      'name_ar': name_ar,
      'name_en': name_en,
      'price': price,
      'image': image,
      'is_active': isActive,
      'description_en': description_en,
      'description_ar': description_ar,
      'created_at': createdAt,
      'combo_steps': comboSteps.map((e) => (e as ComboStepModel).toJson()).toList(),
    };
  }
}

class ComboStepModel extends ComboStepEntity {
  const ComboStepModel({
    super.id,
    required super.stepNumber,
    required super.nameEn,
    required super.nameAr,
    required super.minSelection,
    required super.maxSelection,
    required super.items,
  });

  factory ComboStepModel.fromJson(Map<String, dynamic> json) {

    List<ComboStepItemEntity> items = [];

    // Try to get items from different possible keys
    if (json['items'] != null) {
      final itemsList = json['items'] as List<dynamic>;
      items = itemsList.map((e) => ComboStepItemModel.fromJson(e as Map<String, dynamic>)).toList();
    } else if (json['combo_step_items'] != null) {
      final itemsList = json['combo_step_items'] as List<dynamic>;
      items = itemsList.map((e) => ComboStepItemModel.fromJson(e as Map<String, dynamic>)).toList();
    }

    return ComboStepModel(
      id: json['id'] ?? 0,
      stepNumber: json['step_number'] ?? json['sort_order'] ?? 0,
      nameEn: json['name_en'] ?? '',
      nameAr: json['name_ar'] ?? '',
      minSelection: json['min_selection'] ?? json['min_select'] ?? 0,
      maxSelection: json['max_selection'] ?? json['max_select'] ?? 0,
      items: items,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id':id,
      'step_number': stepNumber,
      'name_en': nameEn,
      'name_ar': nameAr,
      'min_selection': minSelection,
      'max_selection': maxSelection,
      'items': items.map((e) => (e as ComboStepItemModel).toJson()).toList(),
    };
  }
}

class ComboStepItemModel extends ComboStepItemEntity {
  const ComboStepItemModel({
    required super.id,
    required super.menuItemId,
    required super.nameEn,
    required super.nameAr,
    required super.originalPrice,
    required super.minQuantity,
    required super.maxQuantity,
  });

  factory ComboStepItemModel.fromJson(Map<String, dynamic> json) {
    return ComboStepItemModel(
      id: json['id'] ?? json['menu_item_id'] ?? 0,
      menuItemId: json['menu_item_id'] as int,
      nameEn: json['item_name_en'] ?? '',
      nameAr: json['item_name_ar'] ?? '',
      originalPrice: json['original_price']?.toString() ??
          json['extra_price']?.toString() ??
          json['price']?.toString() ??
          '0',
      minQuantity: json['min_quantity'] ?? json['min_qty'] ?? 0,
      maxQuantity: json['max_quantity'] ?? json['max_qty'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_en': nameEn,
      'name_ar': nameAr,
      'original_price': originalPrice,
      'min_quantity': minQuantity,
      'max_quantity': maxQuantity,
    };
  }
}