import 'package:equatable/equatable.dart';

class SectionEntity extends Equatable{
  final int? id;
  final int restaurantId;
  final String nameEn;
  final String nameAr;
  final String descriptionEn;
  final String descriptionAr;

  const SectionEntity({
    this.id,
    required this.restaurantId,
    required this.nameEn,
    required this.nameAr,
    required this.descriptionEn,
    required this.descriptionAr,
  });

  @override
  List<Object?> get props => [id, restaurantId, nameEn, nameAr, descriptionEn, descriptionAr];
}