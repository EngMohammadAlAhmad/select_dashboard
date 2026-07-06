import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';
import 'package:select_dashboard/features/restaurants/domain/repositories/restaurant_repository.dart';

class GetAllRestaurantsUseCase {
  final RestaurantRepository restaurantRepository;

  GetAllRestaurantsUseCase({required this.restaurantRepository});

  Future<Either<Failure, List<RestaurantEntity>>> call() {
    return restaurantRepository.getAllRestaurants();
  }

}