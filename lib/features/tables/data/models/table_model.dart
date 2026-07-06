import 'package:select_dashboard/features/tables/domain/entities/table_entity.dart';

class TableModel extends TableEntity {
  const TableModel({
    required super.id,
    required super.restaurantId,
    required super.tableNumber,
    super.seats,
    super.status,
    super.sectionId,
    required super.qrCode,
    super.reservationStartTime,
    super.guestName,
    super.guestMobile,
    super.reservationNote,
    super.guestCount,
    required super.isActive,
  });

  factory TableModel.fromJson(Map<String, dynamic> json) {
    return TableModel(
      id: json['id'] ?? 0,
      restaurantId: json['restaurant_id'] ?? 0,
      tableNumber: json['table_number'] ?? '',
      seats: json["seats"] ?? 0,
      status: json["status"] ?? 0,
      sectionId: json["section_id"] ?? 0,
      qrCode: json['qr_code'] ?? '',
      reservationStartTime: json['reservation_start_time'] ?? '',
      guestName: json['guest_name'] ?? '',
      guestMobile: json['guest_mobile'] ?? '',
      reservationNote: json['reservation_note'] ?? '',
      guestCount: json['guest_count'] ?? 0,
      isActive: json['is_active'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurant_id': restaurantId,
      'table_number': tableNumber,
      'seats': seats,
      'status': status,
      'section_id': sectionId,
      'qr_code': qrCode,
      'reservation_start_time': reservationStartTime,
      'guest_name': guestName,
      'guest_mobile': guestMobile,
      'reservation_note': reservationNote,
      'guest_count': guestCount,
      'is_active': isActive,
    };
  }

}