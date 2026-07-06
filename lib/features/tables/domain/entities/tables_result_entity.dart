import 'package:equatable/equatable.dart';
import 'table_entity.dart';

class TableStatusCountsEntity extends Equatable {
  final int equipped;
  final int available;
  final int reserved;

  const TableStatusCountsEntity({
    required this.equipped,
    required this.available,
    required this.reserved,
  });

  @override
  List<Object> get props => [equipped, available, reserved];
}

class TablesResultEntity extends Equatable {
  final List<TableEntity> tables;
  final TableStatusCountsEntity statusCounts;

  const TablesResultEntity({
    required this.tables,
    required this.statusCounts,
  });

  @override
  List<Object> get props => [tables, statusCounts];
}
