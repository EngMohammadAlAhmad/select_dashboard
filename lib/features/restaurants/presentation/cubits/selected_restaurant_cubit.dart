import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';

class SelectedRestaurantCubit extends Cubit<RestaurantEntity?> {
  SelectedRestaurantCubit() : super(null);

  void setRestaurant(RestaurantEntity restaurant) {
    emit(restaurant);
  }

  void clear() {
    emit(null);
  }
}
