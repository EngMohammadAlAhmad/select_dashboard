import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/change_password_params.dart';
import 'package:select_dashboard/features/settings/domain/repositories/settings_repository.dart';
import 'package:select_dashboard/features/settings/domain/usecases/change_password_use_case.dart';

void main() {
  group('ChangePasswordUseCase', () {
    test('returns success when repository succeeds', () async {
      final params = ChangePasswordParams(
        oldPassword: 'oldPass123',
        newPassword: 'newPass123',
        confirmNewPassword: 'newPass123',
      );
      final repository = _FakeSettingsRepository(
        response: const Right('password changed'),
      );
      final useCase = ChangePasswordUseCase(settingsRepository: repository);

      final result = await useCase.call(params: params);

      expect(result.isRight(), isTrue);
      expect(
        result.getOrElse(() => throw 'Expected right value'),
        'password changed',
      );
      expect(repository.lastParams, params);
    });

    test('returns Failure when repository fails', () async {
      final params = ChangePasswordParams(
        oldPassword: 'oldPass123',
        newPassword: 'newPass123',
        confirmNewPassword: 'newPass123',
      );
      final failure = Failure(errMessage: 'change password failed');
      final repository = _FakeSettingsRepository(response: Left(failure));
      final useCase = ChangePasswordUseCase(settingsRepository: repository);

      final result = await useCase.call(params: params);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, dynamic>(failure));
      expect(repository.lastParams, params);
    });
  });
}

class _FakeSettingsRepository implements SettingsRepository {
  _FakeSettingsRepository({required this.response});

  final Either<Failure, dynamic> response;
  ChangePasswordParams? lastParams;

  @override
  Future<Either<Failure, dynamic>> changePassword({
    required ChangePasswordParams params,
  }) async {
    lastParams = params;
    return response;
  }
}
