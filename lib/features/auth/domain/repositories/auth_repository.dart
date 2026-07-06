import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/login_params.dart';
import 'package:select_dashboard/features/auth/domain/entities/login_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, LoginEntity>> loginMethod({required LoginParams params});
  Future<Either<Failure, LoginEntity>> logoutMethod();
}