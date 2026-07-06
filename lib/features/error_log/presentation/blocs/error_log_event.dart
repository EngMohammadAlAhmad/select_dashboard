part of 'error_log_bloc.dart';

sealed class ErrorLogEvent extends Equatable {
  const ErrorLogEvent();
}

class GetErrorLogsEvent extends ErrorLogEvent {
  final int pageNumber;
  final int restaurantId;

  const GetErrorLogsEvent({required this.pageNumber, required this.restaurantId});

  @override
  List<Object?> get props => [pageNumber, restaurantId];
}
