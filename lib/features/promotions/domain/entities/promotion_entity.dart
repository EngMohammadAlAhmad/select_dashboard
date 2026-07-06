import 'package:equatable/equatable.dart';

class PromotionEntity extends Equatable {
  final int id;
  final String name_ar;
  final String name_en;
  final int discount_type;
  final String discount_value;
  final int min_quantity;
  final int free_quantity;
  final String? image;
  final bool isActive;
  final String available_from;
  final String available_until;
  final String? description_en;
  final String? description_ar;
  final String target_name;

  const PromotionEntity({
    required this.id,
    required this.name_ar,
    required this.name_en,
    required this.discount_type,
    required this.discount_value,
    required this.min_quantity,
    required this.free_quantity,
    required this.image,
    required this.isActive,
    required this.available_from,
    required this.available_until,
    required this.description_en,
    required this.description_ar,
    required this.target_name,
  });

  @override
  List<Object?> get props => [
        id,
        name_ar,
        name_en,
        discount_type,
        discount_value,
        min_quantity,
        free_quantity,
        image,
        isActive,
        available_from,
        available_until,
        description_en,
        description_ar,
        target_name,
      ];
}
