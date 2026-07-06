import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/restaurants/data/models/restaurant_model.dart';
import 'package:select_dashboard/features/restaurants/domain/repositories/restaurant_repository.dart';

class UpdateRestaurantUseCase {
  final RestaurantRepository restaurantRepository;

  UpdateRestaurantUseCase({required this.restaurantRepository});

  Future<Either<Failure, Map<String, dynamic>>> call({required RestaurantModel restaurant}) {
    return restaurantRepository.updateRestaurant(restaurant: restaurant);
  }

}