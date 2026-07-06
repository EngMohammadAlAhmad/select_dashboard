import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';

class RestaurantModel extends RestaurantEntity {
  const RestaurantModel({super.id, super.parentId, required super.name_ar, required super.name_en, required super.branchCode, required super.email, required super.phone, super.address, super.openingHours, super.locationMapUrl, super.logoUrl, super.timeZone, super.currency, required super.isActive});

  factory RestaurantModel.fromJson(Map<String, dynamic> json) {
    return RestaurantModel(
      id: json['id'] ?? 0,
      parentId: json['parent_id'],
      name_en: json['name_en'] ?? '',
      name_ar: json['name_ar'] ?? '',
      branchCode: json['branch_code'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      openingHours: json['opening_hours'] ?? '',
      locationMapUrl: json['location_map_url'] ?? '',
      logoUrl: json['logo_url'] ?? '',
      timeZone: json['timezone'] ?? '',
      currency: json['currency'] ?? '',
      isActive: json['is_active'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'parent_id': parentId,
      'name_en': name_en,
      'name_ar': name_ar,
      'branch_code': branchCode,
      'email': email,
      'phone': phone,
      'address': address,
      'opening_hours': openingHours,
      'location_map_url': locationMapUrl,
      'logo_url': logoUrl,
      'timezone': timeZone,
      'currency': currency,
      'is_active': isActive,
    };
  }

}