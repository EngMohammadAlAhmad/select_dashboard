import 'package:equatable/equatable.dart';

class ModifierEntity extends Equatable {

  final int id;
  final int groupId;
  final int restaurantId;
  final String nameAr;
  final String nameEn;
  final String groupNameAr;
  final String groupNameEn;
  final String price;
  final bool isActive;

  const ModifierEntity({
    required this.id,
    required this.groupId,
    required this.restaurantId,
    required this.nameAr,
    required this.nameEn,
    required this.groupNameAr,
    required this.groupNameEn,
    required this.price,
    required this.isActive,
  });

  @override
  List<Object?> get props => [id, groupId, restaurantId, nameAr, nameEn, groupNameAr, groupNameEn, price, isActive];

}