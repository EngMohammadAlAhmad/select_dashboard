import 'package:equatable/equatable.dart';

class TaxEntity extends Equatable {
  final int id;
  final String taxRate;
  final String taxAmount;
  final int taxTypeId;
  final String taxName;

  const TaxEntity({
    required this.id,
    required this.taxRate,
    required this.taxAmount,
    required this.taxTypeId,
    required this.taxName,
  });

  @override
  List<Object?> get props =>
      [id, taxRate, taxAmount, taxTypeId, taxName];
}