import 'package:select_dashboard/features/taxes/domain/entities/tax_type_entity.dart';

class TaxTypeModel extends TaxTypeEntity {
  const TaxTypeModel({required super.id, required super.name_ar, required super.name_en, required super.code, required super.tax_calculation_type, required super.isActive});

  factory TaxTypeModel.fromJson(Map<String, dynamic> json) {
    return TaxTypeModel(
      id: json['id'] ?? 0,
      name_en: json['name_en'] ?? '',
      name_ar: json['name_ar'] ?? '',
      code: json['code'] ?? '',
      tax_calculation_type: json['email'] ?? '',
      isActive: json['is_active'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_en': name_en,
      'name_ar': name_ar,
      'code': code,
      'tax_calculation_type': tax_calculation_type,
      'is_active': isActive,
    };
  }

}