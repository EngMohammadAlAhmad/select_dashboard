import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/params/change_password_params.dart';

abstract class SettingsRepository {

  Future<Either<Failure, dynamic>> changePassword({required ChangePasswordParams params});

}
