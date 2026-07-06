import 'package:select_dashboard/features/orders/domain/entities/sub_entities/tax_entity.dart';

class TaxModel extends TaxEntity {
  const TaxModel({
    required super.id,
    required super.taxRate,
    required super.taxAmount,
    required super.taxTypeId,
    required super.taxName,
  });

  factory TaxModel.fromJson(Map<String, dynamic> json) {
    return TaxModel(
      id: json['id'] ?? 0,
      taxRate: json['tax_rate'] ?? '',
      taxAmount: json['tax_amount'] ?? '',
      taxTypeId: json['tax_type_id'] ?? 0,
      taxName: json['tax_name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tax_rate': taxRate,
      'tax_amount': taxAmount,
      'tax_type_id': taxTypeId,
      'tax_name': taxName,
    };
  }
}