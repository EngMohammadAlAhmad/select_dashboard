import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/login_params.dart';
import 'package:select_dashboard/features/auth/domain/entities/login_entity.dart';
import 'package:select_dashboard/features/auth/domain/repositories/auth_repository.dart';
import 'package:select_dashboard/features/auth/domain/usecases/login_use_case.dart';
import 'package:select_dashboard/features/auth/domain/usecases/logout_use_case.dart';

void main() {
  group('LoginUseCase', () {
    test('returns LoginEntity when repository returns success', () async {
      // 1. ARRANGE – set up the scenario
      // 2. ACT    – call the thing you're testing
      // 3. ASSERT – check the result is what you expected
      // => AAA

      // ARRANGE
      final repository = _FakeAuthRepository(
        responseForLogin: Right(
          LoginEntity(token: 'token-123'),
        ), // ← "when login is called, pretend it succeeded"
        responseForLogout: Left(
          UnknownFailure(),
        ), // ← doesn't matter for this test
      );
      final useCase = LoginUseCase(
        authRepository: repository,
      ); // ← inject the fake
      final params = LoginParams(username: 'user', password: 'pass');

      // ACT
      final result = await useCase.call(params: params); // ← run the use case

      // ASSERT
      expect(result.isRight(), isTrue); // ← result should be a success
      expect(
        result,
        Right(LoginEntity(token: 'token-123')),
      ); // ← and contain the exact entity
      expect(
        repository.lastLoginParams?.username,
        'user',
      ); // ← and the params were forwarded correctly
    });

    test('returns Failure when repository returns failure', () async {
      final failure = Failure(errMessage: 'login failed');
      final repository = _FakeAuthRepository(
        responseForLogin: Left(failure),
        responseForLogout: Left(UnknownFailure()),
      );
      final useCase = LoginUseCase(authRepository: repository);
      final params = LoginParams(username: 'user', password: 'pass');

      final result = await useCase.call(params: params);

      expect(result.isLeft(), isTrue);
      expect(result, Left(failure));
    });
  });

  group('LogoutUseCase', () {
    test('returns LoginEntity when repository logout succeeds', () async {
      final repository = _FakeAuthRepository(
        responseForLogin: Left(UnknownFailure()),
        responseForLogout: Right(LoginEntity(token: 'token-logout')),
      );
      final useCase = LogoutUseCase(authRepository: repository);

      final result = await useCase.call();

      expect(result.isRight(), isTrue);
      expect(result, const Right(LoginEntity(token: 'token-logout')));
    });

    test('returns Failure when repository logout fails', () async {
      final failure = Failure(errMessage: 'logout failed');
      final repository = _FakeAuthRepository(
        responseForLogin: Left(UnknownFailure()),
        responseForLogout: Left(failure),
      );
      final useCase = LogoutUseCase(authRepository: repository);

      final result = await useCase.call();

      expect(result.isLeft(), isTrue);
      expect(result, Left(failure));
    });
  });
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({
    required this.responseForLogin,
    required this.responseForLogout,
  });

  final Either<Failure, LoginEntity> responseForLogin;
  final Either<Failure, LoginEntity> responseForLogout;
  LoginParams? lastLoginParams;

  @override
  Future<Either<Failure, LoginEntity>> loginMethod({
    required LoginParams params,
  }) async {
    lastLoginParams = params;
    return responseForLogin;
  }

  @override
  Future<Either<Failure, LoginEntity>> logoutMethod() async {
    return responseForLogout;
  }
}
