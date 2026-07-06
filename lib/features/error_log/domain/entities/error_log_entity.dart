import 'package:equatable/equatable.dart';

class ErrorLogEntity extends Equatable{
  final int id;
  final String module;
  final String action;
  final String errorKey;
  final String errorMessage;
  final String? traceId;
  final String createdAt;

  const ErrorLogEntity({
    required this.id,
    required this.module,
    required this.action,
    required this.errorKey,
    required this.errorMessage,
    required this.traceId,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, module, action, errorKey, errorMessage, traceId, createdAt];
}