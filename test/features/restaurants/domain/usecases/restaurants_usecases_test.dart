import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/restaurants/data/models/restaurant_model.dart';
import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';
import 'package:select_dashboard/features/restaurants/domain/repositories/restaurant_repository.dart';
import 'package:select_dashboard/features/restaurants/domain/usecases/add_restaurant_use_case.dart';
import 'package:select_dashboard/features/restaurants/domain/usecases/get_all_restaurants_use_case.dart';
import 'package:select_dashboard/features/restaurants/domain/usecases/get_restaurant_by_id_use_case.dart';
import 'package:select_dashboard/features/restaurants/domain/usecases/update_restaurant_use_case.dart';

void main() {
  group('GetAllRestaurantsUseCase', () {
    test('returns a list of restaurants when repository succeeds', () async {
      final restaurants = [
        const RestaurantEntity(
          id: 1,
          parentId: null,
          name_en: 'Restaurant One',
          name_ar: 'مطعم واحد',
          branchCode: 'BR1',
          email: 'one@example.com',
          phone: '1234567890',
          address: 'Address 1',
          openingHours: '9-5',
          locationMapUrl: null,
          logoUrl: null,
          timeZone: null,
          currency: 'USD',
          isActive: true,
        ),
      ];
      final repository = _FakeRestaurantRepository(
        responseForGetAllRestaurants: Right(restaurants),
        responseForGetRestaurantById: Left(UnknownFailure()),
        responseForAddRestaurant: Left(UnknownFailure()),
        responseForUpdateRestaurant: Left(UnknownFailure()),
      );
      final useCase = GetAllRestaurantsUseCase(
        restaurantRepository: repository,
      );

      final result = await useCase.call();

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => throw 'Expected right value').length, 1);
    });

    test('returns Failure when repository fails', () async {
      final failure = Failure(errMessage: 'fetch restaurants failed');
      final repository = _FakeRestaurantRepository(
        responseForGetAllRestaurants: Left(failure),
        responseForGetRestaurantById: Left(UnknownFailure()),
        responseForAddRestaurant: Left(UnknownFailure()),
        responseForUpdateRestaurant: Left(UnknownFailure()),
      );
      final useCase = GetAllRestaurantsUseCase(
        restaurantRepository: repository,
      );

      final result = await useCase.call();

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, List<RestaurantEntity>>(failure));
    });
  });

  group('GetRestaurantByIdUseCase', () {
    test('returns a restaurant when repository succeeds', () async {
      final restaurant = const RestaurantEntity(
        id: 2,
        parentId: null,
        name_en: 'Restaurant Two',
        name_ar: 'مطعم اثنين',
        branchCode: 'BR2',
        email: 'two@example.com',
        phone: '0987654321',
        address: 'Address 2',
        openingHours: '10-6',
        locationMapUrl: null,
        logoUrl: null,
        timeZone: null,
        currency: 'EUR',
        isActive: false,
      );
      final repository = _FakeRestaurantRepository(
        responseForGetAllRestaurants: const Right([]),
        responseForGetRestaurantById: Right(restaurant),
        responseForAddRestaurant: Left(UnknownFailure()),
        responseForUpdateRestaurant: Left(UnknownFailure()),
      );
      final useCase = GetRestaurantByIdUseCase(
        restaurantRepository: repository,
      );

      final result = await useCase.call(restId: 2);

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => throw 'Expected right value').id, 2);
    });

    test('returns Failure when repository fails', () async {
      final failure = Failure(errMessage: 'restaurant not found');
      final repository = _FakeRestaurantRepository(
        responseForGetAllRestaurants: const Right([]),
        responseForGetRestaurantById: Left(failure),
        responseForAddRestaurant: Left(UnknownFailure()),
        responseForUpdateRestaurant: Left(UnknownFailure()),
      );
      final useCase = GetRestaurantByIdUseCase(
        restaurantRepository: repository,
      );

      final result = await useCase.call(restId: 2);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, RestaurantEntity>(failure));
    });
  });

  group('AddRestaurantUseCase', () {
    test('returns map when repository succeeds', () async {
      final model = const RestaurantModel(
        id: 3,
        parentId: null,
        name_en: 'Restaurant Three',
        name_ar: 'مطعم ثلاثة',
        branchCode: 'BR3',
        email: 'three@example.com',
        phone: '1112223333',
        address: 'Address 3',
        openingHours: '8-4',
        locationMapUrl: null,
        logoUrl: null,
        timeZone: null,
        currency: 'GBP',
        isActive: true,
      );
      final repository = _FakeRestaurantRepository(
        responseForGetAllRestaurants: const Right([]),
        responseForGetRestaurantById: Left(UnknownFailure()),
        responseForAddRestaurant: Right(<String, dynamic>{'status': 'created'}),
        responseForUpdateRestaurant: Left(UnknownFailure()),
      );
      final useCase = AddRestaurantUseCase(restaurantRepository: repository);

      final result = await useCase.call(restaurant: model);

      expect(result.isRight(), isTrue);
      expect(
        result.getOrElse(() => throw 'Expected right value')['status'],
        'created',
      );
      expect(repository.lastAddRestaurantModel, model);
    });

    test('returns Failure when repository fails', () async {
      final model = const RestaurantModel(
        id: 3,
        parentId: null,
        name_en: 'Restaurant Three',
        name_ar: 'مطعم ثلاثة',
        branchCode: 'BR3',
        email: 'three@example.com',
        phone: '1112223333',
        address: 'Address 3',
        openingHours: '8-4',
        locationMapUrl: null,
        logoUrl: null,
        timeZone: null,
        currency: 'GBP',
        isActive: true,
      );
      final failure = Failure(errMessage: 'add failed');
      final repository = _FakeRestaurantRepository(
        responseForGetAllRestaurants: const Right([]),
        responseForGetRestaurantById: Left(UnknownFailure()),
        responseForAddRestaurant: Left(failure),
        responseForUpdateRestaurant: Left(UnknownFailure()),
      );
      final useCase = AddRestaurantUseCase(restaurantRepository: repository);

      final result = await useCase.call(restaurant: model);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, Map<String, dynamic>>(failure));
    });
  });

  group('UpdateRestaurantUseCase', () {
    test('returns map when repository succeeds', () async {
      final model = const RestaurantModel(
        id: 4,
        parentId: null,
        name_en: 'Restaurant Four',
        name_ar: 'مطعم أربعة',
        branchCode: 'BR4',
        email: 'four@example.com',
        phone: '4445556666',
        address: 'Address 4',
        openingHours: '7-3',
        locationMapUrl: null,
        logoUrl: null,
        timeZone: null,
        currency: 'AUD',
        isActive: false,
      );
      final repository = _FakeRestaurantRepository(
        responseForGetAllRestaurants: const Right([]),
        responseForGetRestaurantById: Left(UnknownFailure()),
        responseForAddRestaurant: Left(UnknownFailure()),
        responseForUpdateRestaurant: Right(<String, dynamic>{
          'status': 'updated',
        }),
      );
      final useCase = UpdateRestaurantUseCase(restaurantRepository: repository);

      final result = await useCase.call(restaurant: model);

      expect(result.isRight(), isTrue);
      expect(
        result.getOrElse(() => throw 'Expected right value')['status'],
        'updated',
      );
      expect(repository.lastUpdateRestaurantModel, model);
    });

    test('returns Failure when repository fails', () async {
      final model = const RestaurantModel(
        id: 4,
        parentId: null,
        name_en: 'Restaurant Four',
        name_ar: 'مطعم أربعة',
        branchCode: 'BR4',
        email: 'four@example.com',
        phone: '4445556666',
        address: 'Address 4',
        openingHours: '7-3',
        locationMapUrl: null,
        logoUrl: null,
        timeZone: null,
        currency: 'AUD',
        isActive: false,
      );
      final failure = Failure(errMessage: 'update failed');
      final repository = _FakeRestaurantRepository(
        responseForGetAllRestaurants: const Right([]),
        responseForGetRestaurantById: Left(UnknownFailure()),
        responseForAddRestaurant: Left(UnknownFailure()),
        responseForUpdateRestaurant: Left(failure),
      );
      final useCase = UpdateRestaurantUseCase(restaurantRepository: repository);

      final result = await useCase.call(restaurant: model);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, Map<String, dynamic>>(failure));
    });
  });
}

class _FakeRestaurantRepository implements RestaurantRepository {
  _FakeRestaurantRepository({
    required this.responseForGetAllRestaurants,
    required this.responseForGetRestaurantById,
    required this.responseForAddRestaurant,
    required this.responseForUpdateRestaurant,
  });

  final Either<Failure, List<RestaurantEntity>> responseForGetAllRestaurants;
  final Either<Failure, RestaurantEntity> responseForGetRestaurantById;
  final Either<Failure, Map<String, dynamic>> responseForAddRestaurant;
  final Either<Failure, Map<String, dynamic>> responseForUpdateRestaurant;

  RestaurantModel? lastAddRestaurantModel;
  RestaurantModel? lastUpdateRestaurantModel;

  @override
  Future<Either<Failure, Map<String, dynamic>>> addRestaurant({
    required RestaurantModel restaurant,
  }) async {
    lastAddRestaurantModel = restaurant;
    return responseForAddRestaurant;
  }

  @override
  Future<Either<Failure, List<RestaurantEntity>>> getAllRestaurants() async {
    return responseForGetAllRestaurants;
  }

  @override
  Future<Either<Failure, RestaurantEntity>> getRestaurantById({
    required int restId,
  }) async {
    return responseForGetRestaurantById;
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> updateRestaurant({
    required RestaurantModel restaurant,
  }) async {
    lastUpdateRestaurantModel = restaurant;
    return responseForUpdateRestaurant;
  }
}
