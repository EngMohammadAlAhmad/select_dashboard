import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:select_dashboard/core/enums/request_state.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/features/error_log/domain/entities/error_log_entity.dart';
import 'package:select_dashboard/features/error_log/domain/usecases/get_error_logs_use_case.dart';

part 'error_log_event.dart';

class ErrorLogBloc extends Bloc<ErrorLogEvent, BaseState<List<ErrorLogEntity>>> {
  final GetErrorLogsUseCase getErrorLogsUseCase;

  ErrorLogBloc({
    required this.getErrorLogsUseCase,
  }) : super(BaseState<List<ErrorLogEntity>>()) {
    on<ErrorLogEvent>((event, emit) async {
      if (event is GetErrorLogsEvent) {
        emit(state.copyWith(requestStatus: RequestStatus.loading));

        final failureOrSuccess = await getErrorLogsUseCase.call(
          pageNumber: event.pageNumber,
          restaurantId: event.restaurantId,
        );

        failureOrSuccess.fold(
              (left) => emit(state.copyWith(
            requestStatus: RequestStatus.error,
            message: left.errMessage,
          )),
              (right) {
            emit(state.copyWith(
              requestStatus: RequestStatus.success,
              hasReachedMax: right.isEmpty || right.length < 10,
              data: right, // Replace the entire list with the current page's data
            ));
          },
        );
      }
    });
  }
}