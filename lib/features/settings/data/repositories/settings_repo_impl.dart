import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/exceptions.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/change_password_params.dart';
import 'package:select_dashboard/features/settings/data/datasources/settings_datasource.dart';
import 'package:select_dashboard/features/settings/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl extends SettingsRepository {
  final SettingsDatasource settingsDatasource;

  SettingsRepositoryImpl({required this.settingsDatasource});

  @override
  Future<Either<Failure, dynamic>> changePassword({required ChangePasswordParams params}) async {
    try {
      final response = await settingsDatasource.changePassword(params: params);
      return Right(response);
    } on ServerException catch (e) {
      return Left(Failure(errMessage: e.errorModel.errorMessage));
    }
  }

}