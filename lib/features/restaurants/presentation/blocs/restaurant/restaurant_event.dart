part of 'restaurant_bloc.dart';

sealed class RestaurantEvent extends Equatable {
  const RestaurantEvent();
}

class GetAllRestaurantsEvent extends RestaurantEvent {

  @override
  List<Object?> get props => [];

}