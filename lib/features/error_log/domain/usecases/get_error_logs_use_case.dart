import 'package:dartz/dartz.dart';
import 'package:select_dashboard/core/errors/failure.dart';
import 'package:select_dashboard/features/error_log/domain/entities/error_log_entity.dart';
import 'package:select_dashboard/features/error_log/domain/repositories/error_log_repository.dart';

class GetErrorLogsUseCase {
  final ErrorLogRepository errorLogRepository;

  GetErrorLogsUseCase({required this.errorLogRepository});

  Future<Either<Failure, List<ErrorLogEntity>>> call({
    required int pageNumber,
    required int restaurantId,
  }) {
    return errorLogRepository.getErrorLogs(
      pageNumber: pageNumber,
    );
  }

}