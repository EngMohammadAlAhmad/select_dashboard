import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';
import 'package:select_dashboard/features/restaurants/domain/repositories/restaurant_repository.dart';

class GetRestaurantByIdUseCase {
  final RestaurantRepository restaurantRepository;

  GetRestaurantByIdUseCase({required this.restaurantRepository});

  Future<Either<Failure, RestaurantEntity>> call({required int restId}) {
    return restaurantRepository.getRestaurantById(restId: restId);
  }

}