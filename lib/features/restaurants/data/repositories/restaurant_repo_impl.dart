import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/utils/handle_repository_call.dart';
import 'package:select_dashboard/features/restaurants/data/datasources/restaurant_remote_datasource.dart';
import 'package:select_dashboard/features/restaurants/data/models/restaurant_model.dart';
import 'package:select_dashboard/features/restaurants/domain/repositories/restaurant_repository.dart';

class RestaurantRepositoryImpl extends RestaurantRepository {
  final RestaurantRemoteDatasource remoteDatasource;

  RestaurantRepositoryImpl({required this.remoteDatasource});

  @override
  Future<Either<Failure, List<RestaurantModel>>> getAllRestaurants() async {
    return handleRepositoryCall(() => remoteDatasource.getAllRestaurants());
  }

  @override
  Future<Either<Failure, RestaurantModel>> getRestaurantById({required int restId}) async {
    return handleRepositoryCall(() => remoteDatasource.getRestaurantById(restId: restId));
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> updateRestaurant({required RestaurantModel restaurant}) async {
    return handleRepositoryCall(() => remoteDatasource.updateRestaurant(restaurant: restaurant));
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> addRestaurant({required RestaurantModel restaurant}) async {
    return handleRepositoryCall(() => remoteDatasource.addRestaurant(restaurant: restaurant));
  }
}