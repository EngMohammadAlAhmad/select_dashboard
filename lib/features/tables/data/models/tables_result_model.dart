import 'package:select_dashboard/features/tables/domain/entities/tables_result_entity.dart';

import 'table_model.dart';

class TablesResultModel extends TablesResultEntity {
  const TablesResultModel({
    required super.tables,
    required super.statusCounts,
  });

  factory TablesResultModel.fromJson(Map<String, dynamic> json) {
    return TablesResultModel(
      tables: (json['items'] as List)
          .map((e) => TableModel.fromJson(e))
          .toList(),
      statusCounts: TableStatusCountsEntity(
        equipped: json['status_counts']['equipped'] ?? 0,
        available: json['status_counts']['available'] ?? 0,
        reserved: json['status_counts']['reserved'] ?? 0,
      ),
    );
  }
}
