import 'package:equatable/equatable.dart';

class TaxTypeEntity extends Equatable{
  final int id;
  final String name_en;
  final String name_ar;
  final String code;
  final String tax_calculation_type;
  final bool isActive;

  const TaxTypeEntity({
    required this.id,
    required this.name_en,
    required this.name_ar,
    required this.code,
    required this.tax_calculation_type,
    required this.isActive,
  });

  @override
  List<Object?> get props => [id, name_en, name_ar, code, tax_calculation_type, isActive];
}