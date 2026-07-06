import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/users/domain/entities/user_entity.dart';
import 'package:select_dashboard/features/users/domain/repositories/users_repository.dart';

class GetUserInfoUseCase {
  final UsersRepository usersRepository;

  GetUserInfoUseCase({required this.usersRepository});

  Future<Either<Failure, UserEntity>> call() {
    return usersRepository.getUserInfo();
  }
}