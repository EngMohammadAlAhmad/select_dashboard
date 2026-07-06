import 'package:equatable/equatable.dart';

class ComboEntity extends Equatable {
  final int id;
  final int restaurantId;
  final String name_ar;
  final String name_en;
  final String price;
  final String? image;
  final bool isActive;
  final String? description_en;
  final String? description_ar;
  final String createdAt;
  final List<ComboStepEntity> comboSteps;

  const ComboEntity({
    required this.id,
    required this.restaurantId,
    required this.name_ar,
    required this.name_en,
    required this.price,
    required this.image,
    required this.isActive,
    required this.description_en,
    required this.description_ar,
    required this.createdAt,
    required this.comboSteps,
  });

  @override
  List<Object?> get props => [
    id,
    restaurantId,
    name_ar,
    name_en,
    price,
    image,
    isActive,
    description_en,
    description_ar,
    createdAt,
    comboSteps,
  ];
}

class ComboStepItemEntity extends Equatable {
  final int id;
  final int menuItemId;
  final String nameEn;
  final String nameAr;
  final String originalPrice;
  final int minQuantity;
  final int maxQuantity;

  const ComboStepItemEntity({
    required this.id,
    required this.menuItemId,
    required this.nameEn,
    required this.nameAr,
    required this.originalPrice,
    required this.minQuantity,
    required this.maxQuantity,
  });

  @override
  List<Object?> get props => [
    id,
    menuItemId,
    nameEn,
    nameAr,
    originalPrice,
    minQuantity,
    maxQuantity
  ];
}

class ComboStepEntity extends Equatable {
  final int? id;
  final int stepNumber;
  final String nameEn;
  final String nameAr;
  final int minSelection;
  final int maxSelection;
  final List<ComboStepItemEntity> items;

  const ComboStepEntity({
    this.id,
    required this.stepNumber,
    required this.nameEn,
    required this.nameAr,
    required this.minSelection,
    required this.maxSelection,
    required this.items,
  });

  @override
  List<Object?> get props => [
    id,
    stepNumber,
    nameEn,
    nameAr,
    minSelection,
    maxSelection,
    items
  ];
}