import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/users/domain/entities/user_entity.dart';
import 'package:select_dashboard/features/users/domain/repositories/users_repository.dart';

class GetAllUsersUseCase {
  final UsersRepository usersRepository;

  GetAllUsersUseCase({required this.usersRepository});

  Future<Either<Failure, List<UserEntity>>> call({required int restaurantId}) {
    return usersRepository.getAllUsers(restaurantId: restaurantId);
  }
}