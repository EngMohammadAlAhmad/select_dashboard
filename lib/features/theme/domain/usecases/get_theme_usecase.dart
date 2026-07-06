import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/theme/domain/entities/theme_entity.dart';
import 'package:select_dashboard/features/theme/domain/repositories/theme_repository.dart';

class GetThemeUseCase {
  final ThemeRepository themeRepository;

  GetThemeUseCase({required this.themeRepository});

  Future<Either<Failure, ThemeEntity>> call() {
    return themeRepository.getTheme();
  }
}