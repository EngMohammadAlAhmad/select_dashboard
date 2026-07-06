import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/users/add_user_params.dart';
import 'package:select_dashboard/features/users/domain/entities/user_entity.dart';
import 'package:select_dashboard/features/users/domain/repositories/users_repository.dart';
import 'package:select_dashboard/features/users/domain/usecases/add_user_use_case.dart';
import 'package:select_dashboard/features/users/domain/usecases/get_all_users_use_case.dart';
import 'package:select_dashboard/features/users/domain/usecases/get_user_info_use_case.dart';

void main() {
  group('GetUserInfoUseCase', () {
    test('returns UserEntity when repository succeeds', () async {
      final repository = _FakeUsersRepository(
        responseForGetUserInfo: const Right(
          UserEntity(
            id: 1,
            name: 'Test User',
            email: 'test@example.com',
            role: 'admin',
            isActive: true,
          ),
        ),
        responseForAddUser: const Right('success'),
        responseForGetAllUsers: const Right([]),
      );
      final useCase = GetUserInfoUseCase(usersRepository: repository);

      final result = await useCase.call();

      expect(result.isRight(), isTrue);
      expect(
        result.getOrElse(() => throw 'Expected right value').name,
        'Test User',
      );
      expect(repository.getUserInfoCalled, isTrue);
    });

    test('returns Failure when repository fails', () async {
      final failure = Failure(errMessage: 'user info error');
      final repository = _FakeUsersRepository(
        responseForGetUserInfo: Left(failure),
        responseForAddUser: const Right('success'),
        responseForGetAllUsers: const Right([]),
      );
      final useCase = GetUserInfoUseCase(usersRepository: repository);

      final result = await useCase.call();

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, UserEntity>(failure));
    });
  });

  group('GetAllUsersUseCase', () {
    test('returns list of users when repository succeeds', () async {
      final users = [
        const UserEntity(
          id: 1,
          name: 'User One',
          email: 'one@example.com',
          role: 'staff',
          isActive: true,
        ),
      ];
      final repository = _FakeUsersRepository(
        responseForGetUserInfo: const Right(
          UserEntity(
            id: 10,
            name: 'Dummy',
            email: 'dummy@example.com',
            role: 'staff',
            isActive: false,
          ),
        ),
        responseForAddUser: const Right('success'),
        responseForGetAllUsers: Right(users),
      );
      final useCase = GetAllUsersUseCase(usersRepository: repository);

      final result = await useCase.call(restaurantId: 5);

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => throw 'Expected right value').length, 1);
      expect(result.getOrElse(() => throw 'Expected right value').first.id, 1);
      expect(repository.lastRestaurantId, 5);
    });

    test('returns Failure when repository fails', () async {
      final failure = Failure(errMessage: 'get all users error');
      final repository = _FakeUsersRepository(
        responseForGetUserInfo: const Right(
          UserEntity(
            id: 10,
            name: 'Dummy',
            email: 'dummy@example.com',
            role: 'staff',
            isActive: false,
          ),
        ),
        responseForAddUser: const Right('success'),
        responseForGetAllUsers: Left(failure),
      );
      final useCase = GetAllUsersUseCase(usersRepository: repository);

      final result = await useCase.call(restaurantId: 5);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, List<UserEntity>>(failure));
    });
  });

  group('AddUserUseCase', () {
    test('returns success when repository add succeeds', () async {
      final params = AddUserParams(
        restaurantId: 5,
        name: 'New User',
        email: 'new@example.com',
        password: 'password',
        role: 'staff',
      );
      final repository = _FakeUsersRepository(
        responseForGetUserInfo: const Right(
          UserEntity(
            id: 10,
            name: 'Dummy',
            email: 'dummy@example.com',
            role: 'staff',
            isActive: false,
          ),
        ),
        responseForAddUser: const Right('created'),
        responseForGetAllUsers: const Right([]),
      );
      final useCase = AddUserUseCase(usersRepository: repository);

      final result = await useCase.call(params: params);

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => throw 'Expected right value'), 'created');
      expect(repository.lastAddUserParams, params);
    });

    test('returns Failure when repository add fails', () async {
      final params = AddUserParams(
        restaurantId: 5,
        name: 'New User',
        email: 'new@example.com',
        password: 'password',
        role: 'staff',
      );
      final failure = Failure(errMessage: 'add user failed');
      final repository = _FakeUsersRepository(
        responseForGetUserInfo: const Right(
          UserEntity(
            id: 10,
            name: 'Dummy',
            email: 'dummy@example.com',
            role: 'staff',
            isActive: false,
          ),
        ),
        responseForAddUser: Left(failure),
        responseForGetAllUsers: const Right([]),
      );
      final useCase = AddUserUseCase(usersRepository: repository);

      final result = await useCase.call(params: params);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, dynamic>(failure));
      expect(repository.lastAddUserParams, params);
    });
  });
}

class _FakeUsersRepository implements UsersRepository {
  _FakeUsersRepository({
    required this.responseForGetUserInfo,
    required this.responseForAddUser,
    required this.responseForGetAllUsers,
  });

  final Either<Failure, UserEntity> responseForGetUserInfo;
  final Either<Failure, dynamic> responseForAddUser;
  final Either<Failure, List<UserEntity>> responseForGetAllUsers;

  bool getUserInfoCalled = false;
  int? lastRestaurantId;
  AddUserParams? lastAddUserParams;

  @override
  Future<Either<Failure, UserEntity>> getUserInfo() async {
    getUserInfoCalled = true;
    return responseForGetUserInfo;
  }

  @override
  Future<Either<Failure, dynamic>> addUser({
    required AddUserParams params,
  }) async {
    lastAddUserParams = params;
    return responseForAddUser;
  }

  @override
  Future<Either<Failure, List<UserEntity>>> getAllUsers({
    required int restaurantId,
  }) async {
    lastRestaurantId = restaurantId;
    return responseForGetAllUsers;
  }
}
