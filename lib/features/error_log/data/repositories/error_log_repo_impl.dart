import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/core/utils/handle_repository_call.dart';
import 'package:select_dashboard/features/error_log/data/datasources/error_log_remote_datasource.dart';
import 'package:select_dashboard/features/error_log/domain/entities/error_log_entity.dart';
import 'package:select_dashboard/features/error_log/domain/repositories/error_log_repository.dart';

class ErrorLogRepositoryImpl extends ErrorLogRepository {
  final ErrorLogRemoteDatasource errorLogRemoteDatasource;

  ErrorLogRepositoryImpl({required this.errorLogRemoteDatasource});

  @override
  Future<Either<Failure, List<ErrorLogEntity>>> getErrorLogs({required int pageNumber}) async {
    return handleRepositoryCall(() => errorLogRemoteDatasource.getErrorLogs(pageNumber: pageNumber),
    );
  }
}