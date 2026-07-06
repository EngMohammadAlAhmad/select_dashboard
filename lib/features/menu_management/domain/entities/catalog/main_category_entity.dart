import 'package:equatable/equatable.dart';

class MainCategoryEntity extends Equatable{
  final int? id;
  final int? parentId;
  final String name;
  final int itemsCount;
  final String image;
  final bool isActive;

  const MainCategoryEntity({
    required this.id,
    required this.parentId,
    required this.name,
    required this.itemsCount,
    required this.image,
    required this.isActive,
  });

  @override
  List<Object?> get props => [id, parentId, name, itemsCount, image, isActive];
}