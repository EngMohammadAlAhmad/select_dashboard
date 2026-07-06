import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/auth/domain/entities/login_entity.dart';
import 'package:select_dashboard/features/auth/domain/repositories/auth_repository.dart';

class LogoutUseCase {
  final AuthRepository authRepository;

  LogoutUseCase({required this.authRepository});

  Future<Either<Failure, LoginEntity>> call() {
    return authRepository.logoutMethod();
  }
}