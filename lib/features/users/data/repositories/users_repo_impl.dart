import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/users/add_user_params.dart';
import 'package:select_dashboard/core/utils/handle_repository_call.dart';
import 'package:select_dashboard/features/users/data/datasources/users_datasource.dart';
import 'package:select_dashboard/features/users/domain/entities/user_entity.dart';
import 'package:select_dashboard/features/users/domain/repositories/users_repository.dart';

class UsersRepositoryImpl extends UsersRepository {
  final UsersDatasource usersDatasource;

  UsersRepositoryImpl({required this.usersDatasource});

  @override
  Future<Either<Failure, UserEntity>> getUserInfo() async {
    return handleRepositoryCall(() => usersDatasource.getUserInfo());
  }

  @override
  Future<Either<Failure, dynamic>> addUser({required AddUserParams params}) async {
    return handleRepositoryCall(() => usersDatasource.addUser(params: params));
  }

  @override
  Future<Either<Failure, List<UserEntity>>> getAllUsers({required int restaurantId}) async {
    return handleRepositoryCall(() => usersDatasource.getAllUsers(restaurantId: restaurantId));
  }
}