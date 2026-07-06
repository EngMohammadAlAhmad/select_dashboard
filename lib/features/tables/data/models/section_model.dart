import 'package:select_dashboard/features/tables/domain/entities/section_entity.dart';

class SectionModel extends SectionEntity {
  const SectionModel({required super.id, required super.restaurantId, required super.nameEn, required super.nameAr, required super.descriptionEn, required super.descriptionAr});

  factory SectionModel.fromJson(Map<String, dynamic> json) {
    return SectionModel(
      id: json['id'] ?? 0,
      restaurantId: json['restaurant_id'] ?? 0,
      nameEn: json['name_en'] ?? '',
      nameAr: json["name_ar"] ?? '',
      descriptionEn: json["description_en"] ?? '',
      descriptionAr: json['description_ar'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurant_id': restaurantId,
      'name_en': nameEn,
      'name_ar': nameAr,
      'description_en': descriptionEn,
      'description_ar': descriptionAr,
    };
  }

}