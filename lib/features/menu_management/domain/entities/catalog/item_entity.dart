import 'package:equatable/equatable.dart';

class ItemEntity extends Equatable{
  final int id;
  final String nameAr;
  final String nameEn;
  final String price;
  final String descriptionAr;
  final String descriptionEn;
  final String? image;
  final bool isActive;

  const ItemEntity({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.price,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.image,
    required this.isActive,
  });

  @override
  List<Object?> get props => [id, nameAr, nameEn, price, descriptionAr, descriptionEn, image, isActive];
}