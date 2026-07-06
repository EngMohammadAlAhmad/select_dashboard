import 'package:equatable/equatable.dart';

class RestaurantEntity extends Equatable{
  final int? id;
  final int? parentId;
  final String name_en;
  final String name_ar;
  final String branchCode;
  final String email;
  final String phone;
  final String? address;
  final String? openingHours;
  final String? locationMapUrl;
  final String? logoUrl;
  final String? timeZone;
  final String? currency;
  final bool isActive;

  const RestaurantEntity({
    required this.id,
    required this.parentId,
    required this.name_en,
    required this.name_ar,
    required this.branchCode,
    required this.email,
    required this.phone,
    required this.address,
    required this.openingHours,
    required this.locationMapUrl,
    required this.logoUrl,
    required this.timeZone,
    required this.currency,
    required this.isActive,
  });

  @override
  List<Object?> get props => [id, parentId, name_en, name_ar, branchCode, email, phone, address, openingHours, locationMapUrl, logoUrl, timeZone, currency, isActive];
}