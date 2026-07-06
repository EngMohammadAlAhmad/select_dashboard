import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/restaurants/data/models/restaurant_model.dart';
import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';

abstract class RestaurantRepository {

  Future<Either<Failure, List<RestaurantEntity>>> getAllRestaurants();
  Future<Either<Failure, RestaurantEntity>> getRestaurantById({required int restId});
  Future<Either<Failure, Map<String, dynamic>>> updateRestaurant({required RestaurantModel restaurant});
  Future<Either<Failure, Map<String, dynamic>>> addRestaurant({required RestaurantModel restaurant});

}
