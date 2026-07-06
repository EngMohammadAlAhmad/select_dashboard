import 'package:equatable/equatable.dart';

class TaxRuleEntity extends Equatable{
  final int id;
  final int restaurantId;
  final int taxTypeId;
  final String rate;
  final int? categoryId;
  final String availableFrom;
  final String availableUntil;
  final bool appliesToAllItems;
  final bool isActive;

  const TaxRuleEntity({
    required this.id,
    required this.restaurantId,
    required this.taxTypeId,
    required this.rate,
    required this.categoryId,
    required this.availableFrom,
    required this.availableUntil,
    required this.appliesToAllItems,
    required this.isActive,
  });

  @override
  List<Object?> get props => [id, restaurantId, taxTypeId, rate, categoryId, availableFrom, availableUntil, appliesToAllItems, isActive];
}