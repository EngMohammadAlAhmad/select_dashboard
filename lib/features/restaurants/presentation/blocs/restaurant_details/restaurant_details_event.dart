part of 'restaurant_details_bloc.dart';

sealed class RestaurantDetailsEvent extends Equatable {
  const RestaurantDetailsEvent();
}

class GetRestaurantByIdEvent extends RestaurantDetailsEvent {
  final int restaurantId;

  const GetRestaurantByIdEvent({required this.restaurantId});

  @override
  List<Object?> get props => [restaurantId];
}

class UpdateRestaurantEvent extends RestaurantDetailsEvent {
  final RestaurantModel restaurantModel;

  const UpdateRestaurantEvent({required this.restaurantModel});

  @override
  List<Object?> get props => [restaurantModel];
}

class AddRestaurantEvent extends RestaurantDetailsEvent {
  final RestaurantModel restaurantModel;

  const AddRestaurantEvent({required this.restaurantModel});

  @override
  List<Object?> get props => [restaurantModel];
}