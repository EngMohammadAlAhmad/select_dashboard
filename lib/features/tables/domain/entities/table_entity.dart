import 'package:equatable/equatable.dart';

class TableEntity extends Equatable{
  final int? id;
  final int restaurantId;
  final String tableNumber;
  final int? seats;
  // occupied:0 - reserved:2 - available :1
  final int? status;
  final int? sectionId;
  final String? qrCode;
  final String? reservationStartTime;
  final String? guestName;
  final String? guestMobile;
  final String? reservationNote;
  final int? guestCount;
  final bool? isActive;

  const TableEntity({
    this.id,
    required this.restaurantId,
    required this.tableNumber,
    this.seats,
    this.status,
    this.sectionId,
    this.qrCode,
    this.reservationStartTime,
    this.guestName,
    this.guestMobile,
    this.reservationNote,
    this.guestCount,
    this.isActive,
  });

  @override
  List<Object?> get props => [id, restaurantId, tableNumber, seats, status, sectionId, qrCode, reservationStartTime, guestName, guestMobile, reservationNote, guestCount, isActive];
}