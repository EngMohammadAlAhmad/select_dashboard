import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/users/add_user_params.dart';
import 'package:select_dashboard/features/users/domain/entities/user_entity.dart';

abstract class UsersRepository {

  Future<Either<Failure, UserEntity>> getUserInfo();
  Future<Either<Failure, dynamic>> addUser({required AddUserParams params});
  Future<Either<Failure, List<UserEntity>>> getAllUsers({required int restaurantId});
}
