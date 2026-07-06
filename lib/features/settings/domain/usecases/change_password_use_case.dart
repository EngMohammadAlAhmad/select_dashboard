import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/change_password_params.dart';
import 'package:select_dashboard/features/settings/domain/repositories/settings_repository.dart';

class ChangePasswordUseCase {
  final SettingsRepository settingsRepository;

  ChangePasswordUseCase({required this.settingsRepository});

  Future<Either<Failure, dynamic>> call({required ChangePasswordParams params}) {
    return settingsRepository.changePassword(params: params);
  }

}