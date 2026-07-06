import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/login_params.dart';
import 'package:select_dashboard/features/auth/domain/entities/login_entity.dart';
import 'package:select_dashboard/features/auth/domain/repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository authRepository;

  LoginUseCase({required this.authRepository});

  Future<Either<Failure, LoginEntity>> call({required LoginParams params}) {
    return authRepository.loginMethod(params: params);
  }
}