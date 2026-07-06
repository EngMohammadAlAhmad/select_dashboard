import 'package:select_dashboard/features/menu_management/domain/entities/modifiers/modifier_group_entity.dart';

class ModifierGroupModel extends ModifierGroupEntity {
  const ModifierGroupModel({
    required super.id,
    required super.nameAr,
    required super.nameEn,
    required super.minSelection,
    required super.maxSelection,
    required super.isRequired,
    required super.selectionType,
    required super.isActive,
  });

  factory ModifierGroupModel.fromJson(Map<String, dynamic> json) {
    return ModifierGroupModel(
      id: json['id'] ?? 0,
      nameAr: json['name_ar'] ?? '',
      nameEn: json['name_en'] ?? '',
      minSelection: json["min_selection"] ?? 0,
      maxSelection: json["max_selection"] ?? 0,
      isRequired: json["is_required"] ?? false,
      selectionType: json['selection_typ'] ?? 0,
      isActive: json['is_active'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_ar': nameAr,
      'name_en': nameEn,
      'min_selection': minSelection,
      'max_selection': maxSelection,
      'is_required': isRequired,
      'selection_typ': selectionType,
      'is_active': isActive,
    };
  }

}