import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/theme/domain/entities/theme_entity.dart';
import 'package:select_dashboard/features/theme/domain/repositories/theme_repository.dart';
import 'package:select_dashboard/features/theme/domain/usecases/get_theme_usecase.dart';
import 'package:select_dashboard/features/theme/domain/usecases/save_theme_usecase.dart';

void main() {
  group('GetThemeUseCase', () {
    test('returns ThemeEntity when repository returns success', () async {
      final repository = _FakeThemeRepository(
        responseForGetTheme: Right(ThemeEntity(themeType: ThemeType.dark)),
        responseForSaveTheme: const Right(unit),
      );
      final useCase = GetThemeUseCase(themeRepository: repository);

      final result = await useCase.call();

      expect(result.isRight(), isTrue);
      expect(
        result.getOrElse(() => throw 'Expected right value').themeType,
        ThemeType.dark,
      );
      expect(repository.getThemeCalled, isTrue);
    });

    test('returns Failure when repository returns failure', () async {
      final failure = Failure(errMessage: 'load theme failed');
      final repository = _FakeThemeRepository(
        responseForGetTheme: Left(failure),
        responseForSaveTheme: const Right(unit),
      );
      final useCase = GetThemeUseCase(themeRepository: repository);

      final result = await useCase.call();

      expect(result.isLeft(), isTrue);
      expect(result, Left(failure));
    });
  });

  group('SaveThemeUseCase', () {
    test('returns Unit when repository save succeeds', () async {
      final theme = ThemeEntity(themeType: ThemeType.light);
      final repository = _FakeThemeRepository(
        responseForGetTheme: Right(ThemeEntity(themeType: ThemeType.dark)),
        responseForSaveTheme: const Right(unit),
      );
      final useCase = SaveThemeUseCase(themeRepository: repository);

      final result = await useCase.call(theme: theme);

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => throw 'Expected right value'), unit);
      expect(repository.savedTheme, theme);
    });

    test('returns Failure when repository save fails', () async {
      final theme = ThemeEntity(themeType: ThemeType.light);
      final failure = Failure(errMessage: 'save theme failed');
      final repository = _FakeThemeRepository(
        responseForGetTheme: Right(ThemeEntity(themeType: ThemeType.dark)),
        responseForSaveTheme: Left(failure),
      );
      final useCase = SaveThemeUseCase(themeRepository: repository);

      final result = await useCase.call(theme: theme);

      expect(result.isLeft(), isTrue);
      expect(result, Left<Failure, Unit>(failure));
      expect(repository.savedTheme, theme);
    });
  });
}

class _FakeThemeRepository implements ThemeRepository {
  _FakeThemeRepository({
    required this.responseForGetTheme,
    required this.responseForSaveTheme,
  });

  final Either<Failure, ThemeEntity> responseForGetTheme;
  final Either<Failure, Unit> responseForSaveTheme;
  bool getThemeCalled = false;
  ThemeEntity? savedTheme;

  @override
  Future<Either<Failure, ThemeEntity>> getTheme() async {
    getThemeCalled = true;
    return responseForGetTheme;
  }

  @override
  Future<Either<Failure, Unit>> saveTheme({required ThemeEntity theme}) async {
    savedTheme = theme;
    return responseForSaveTheme;
  }
}
