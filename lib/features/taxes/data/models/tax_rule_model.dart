import 'package:select_dashboard/features/taxes/domain/entities/tax_rule_entity.dart';

class TaxRuleModel extends TaxRuleEntity {
  const TaxRuleModel({
    required super.id,
    required super.restaurantId,
    required super.taxTypeId,
    required super.rate,
    super.categoryId,
    required super.availableFrom,
    required super.availableUntil,
    required super.appliesToAllItems,
    required super.isActive,
  });

  factory TaxRuleModel.fromJson(Map<String, dynamic> json) {
    return TaxRuleModel(
      id: json['id'] ?? 0,
      restaurantId: json['restaurant_id'] ?? 0,
      taxTypeId: json['tax_type_id'] ?? 0,
      rate: json['rate'] ?? '',
      categoryId: json['category_id'] ?? 0,
      availableFrom: json['available_from'] ?? '',
      availableUntil: json['available_until'] ?? '',
      appliesToAllItems: json['applies_to_all_items'] ?? false,
      isActive: json['is_active'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurant_id': restaurantId,
      'tax_type_id': taxTypeId,
      'rate': rate,
      'category_id': categoryId,
      'available_from': availableFrom,
      'available_until': availableUntil,
      'applies_to_all_items': appliesToAllItems,
      'is_active': isActive,
    };
  }

}