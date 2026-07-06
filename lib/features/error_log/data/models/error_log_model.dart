import 'package:select_dashboard/features/error_log/domain/entities/error_log_entity.dart';

class ErrorLogModel extends ErrorLogEntity {
  const ErrorLogModel({
    required super.id,
    required super.module,
    required super.action,
    required super.errorKey,
    required super.errorMessage,
    required super.traceId,
    required super.createdAt,
  });

  factory ErrorLogModel.fromJson(Map<String, dynamic> json) {
    return ErrorLogModel(
      id: json['id'] ?? 0,
      module: json['module'] ?? '',
      action: json['action'] ?? '',
      errorKey: json['error_key'] ?? '',
      errorMessage: json['error_message'] ?? '',
      traceId: json['trace_id'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'module': module,
      'action': action,
      'error_key': errorKey,
      'error_message': errorMessage,
      'trace_id': traceId,
      'created_at': createdAt,
    };
  }

}