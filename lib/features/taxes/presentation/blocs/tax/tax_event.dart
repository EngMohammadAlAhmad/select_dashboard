part of 'tax_bloc.dart';

sealed class TaxEvent extends Equatable {
  const TaxEvent();
}

class GetAllTaxTypesEvent extends TaxEvent {
  final int restaurantId;

  const GetAllTaxTypesEvent({required this.restaurantId});

  @override
  List<Object?> get props => [restaurantId];
}

class CreateTaxTypeEvent extends TaxEvent{
  final CreateTaxTypeParams params;
  final int restaurantId;

  const CreateTaxTypeEvent({required this.params, required this.restaurantId});

  @override
  List<Object?> get props => [params, restaurantId];
}

class DeleteTaxTypeEvent extends TaxEvent{
  final int id;
  final int restaurantId;

  const DeleteTaxTypeEvent({required this.id, required this.restaurantId});

  @override
  List<Object?> get props => [id, restaurantId];
}

class UpdateTaxTypeEvent extends TaxEvent{
  final UpdateTaxTypeParams params;
  final int restaurantId;

  const UpdateTaxTypeEvent({required this.params, required this.restaurantId});

  @override
  List<Object?> get props => [params, restaurantId];
}

class GetAllTaxRulesEvent extends TaxEvent {
  final int restaurantId;
  final int taxTypeId;

  const GetAllTaxRulesEvent({required this.restaurantId, required this.taxTypeId});

  @override
  List<Object?> get props => [restaurantId, taxTypeId];
}

class CreateTaxRuleEvent extends TaxEvent{
  final CreateTaxRuleParams params;

  const CreateTaxRuleEvent({required this.params});

  @override
  List<Object?> get props => [params];
}

class DeleteTaxRuleEvent extends TaxEvent{
  final int id;
  final int restaurantId;
  final int taxTypeId;

  const DeleteTaxRuleEvent({required this.id, required this.restaurantId, required this.taxTypeId});

  @override
  List<Object?> get props => [id, restaurantId, taxTypeId];
}

class UpdateTaxRuleEvent extends TaxEvent{
  final UpdateTaxRuleParams params;
  final int restaurantId;

  const UpdateTaxRuleEvent({required this.params, required this.restaurantId});

  @override
  List<Object?> get props => [params, restaurantId];
}