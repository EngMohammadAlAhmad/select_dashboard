import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/users/add_user_params.dart';
import 'package:select_dashboard/features/users/domain/repositories/users_repository.dart';

class AddUserUseCase {
  final UsersRepository usersRepository;

  AddUserUseCase({required this.usersRepository});

  Future<Either<Failure, dynamic>> call({required AddUserParams params}) {
    return usersRepository.addUser(params: params);
  }

}