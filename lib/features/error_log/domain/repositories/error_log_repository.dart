import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/error_log/domain/entities/error_log_entity.dart';

abstract class ErrorLogRepository {

  Future<Either<Failure, List<ErrorLogEntity>>> getErrorLogs({required int pageNumber});

}