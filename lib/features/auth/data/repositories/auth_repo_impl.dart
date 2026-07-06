import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/databases/cache/cache_helper.dart';
import 'package:select_dashboard/core/errors/exceptions.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/login_params.dart';
import 'package:select_dashboard/core/utils/handle_repository_call.dart';
import 'package:select_dashboard/features/auth/data/datasources/auth_datasource.dart';
import 'package:select_dashboard/features/auth/data/models/login_model.dart';
import 'package:select_dashboard/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl extends AuthRepository {
  final AuthDataSource authDataSource;

  AuthRepositoryImpl({required this.authDataSource});

  @override
  Future<Either<Failure, LoginModel>> loginMethod({required LoginParams params}) async {
    return handleRepositoryCall(() async {
      var response = await authDataSource.loginMethod(params: params);
      await CacheHelper().saveAuthToken(response.token);
      return response;
    });
  }

  @override
  Future<Either<Failure, LoginModel>> logoutMethod() async {
    return handleRepositoryCall(() => authDataSource.logout(),
      onError: (e) {
        if (e is CacheException) {
          return Failure(errMessage: e.errorMessage);
        }
        throw e;
      },
    );
  }
}