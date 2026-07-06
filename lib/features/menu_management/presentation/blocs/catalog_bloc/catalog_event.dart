part of 'catalog_bloc.dart';

sealed class CatalogEvent extends Equatable {
  const CatalogEvent();
}

class GetAllCategoriesEvent extends CatalogEvent {
  final int restaurantId;

  const GetAllCategoriesEvent({required this.restaurantId});

  @override
  List<Object?> get props => [restaurantId];
}

class GetItemsByCategoryEvent extends CatalogEvent {
  final int restaurantId;
  final int categoryId;

  const GetItemsByCategoryEvent({required this.restaurantId, required this.categoryId});

  @override
  List<Object?> get props => [restaurantId, categoryId];
}

class AddCategoryEvent extends CatalogEvent {
  final AddCategoryParams params;

  const AddCategoryEvent({
    required this.params,
  });

  @override
  List<Object?> get props => [params];
}

class AddItemEvent extends CatalogEvent {
  final AddItemParams params;

  const AddItemEvent({
    required this.params,
  });

  @override
  List<Object?> get props => [params];
}

class DeleteItemEvent extends CatalogEvent {
  final int itemId;
  final int restaurantId;
  final int categoryId;

  const DeleteItemEvent({
    required this.itemId,
    required this.restaurantId,
    required this.categoryId,
  });

  @override
  List<Object?> get props => [itemId, restaurantId, categoryId];
}

class ToggleItemActiveEvent extends CatalogEvent {
  final int itemId;
  final bool isActive;
  final int restaurantId;
  final int categoryId;

  const ToggleItemActiveEvent({
    required this.itemId,
    required this.isActive,
    required this.restaurantId,
    required this.categoryId,
  });

  @override
  List<Object?> get props => [itemId, isActive, restaurantId, categoryId];
}

class ToggleCategoryActiveEvent extends CatalogEvent {
  final int categoryId;
  final bool isActive;
  final int restaurantId;

  const ToggleCategoryActiveEvent({
    required this.categoryId,
    required this.isActive,
    required this.restaurantId,
  });

  @override
  List<Object?> get props => [categoryId, isActive, restaurantId];
}
