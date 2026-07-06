part of 'table_bloc.dart';

abstract class TableEvent extends Equatable {
  const TableEvent();

  @override
  List<Object?> get props => [];
}

class GetTablesByRestaurantEvent extends TableEvent {
  final int restaurantId;
  final int? sectionId;
  final int? status;
  final int pageNumber;

  const GetTablesByRestaurantEvent({
    required this.restaurantId,
    this.sectionId,
    this.status,
    required this.pageNumber,
  });

  @override
  List<Object?> get props => [restaurantId, sectionId, status, pageNumber];
}

class AddTableEvent extends TableEvent {
  final TableEntity tableEntity;
  final int? sectionId;
  final int? status;

  const AddTableEvent({
    required this.tableEntity,
    this.sectionId,
    this.status,
  });

  @override
  List<Object?> get props => [tableEntity, sectionId, status];
}

class DeleteTableEvent extends TableEvent {
  final int tableId;
  final int restaurantId;
  final int? sectionId;
  final int? status;

  const DeleteTableEvent({
    required this.tableId,
    required this.restaurantId,
    this.sectionId,
    this.status,
  });

  @override
  List<Object?> get props => [tableId, restaurantId, sectionId, status];
}

class ToggleTableStatusEvent extends TableEvent {
  final int tableId;
  final bool isActive;
  final int restaurantId;
  final int? sectionId; // Current selected section filter
  final int? status; // Current selected status filter

  const ToggleTableStatusEvent({
    required this.tableId,
    required this.isActive,
    required this.restaurantId,
    this.sectionId,
    this.status,
  });

  @override
  List<Object?> get props => [tableId, isActive, restaurantId, sectionId, status];
}

class AddReservationEvent extends TableEvent {
  final AddReservationParams params;

  const AddReservationEvent({
    required this.params,
  });

  @override
  List<Object?> get props => [params];
}