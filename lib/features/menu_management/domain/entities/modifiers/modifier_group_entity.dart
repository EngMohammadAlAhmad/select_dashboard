import 'package:equatable/equatable.dart';

class ModifierGroupEntity extends Equatable {

  final int id;
  final String nameAr;
  final String nameEn;
  final int minSelection;
  final int maxSelection;
  final bool isRequired;
  final int selectionType;
  final bool isActive;

  const ModifierGroupEntity({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.minSelection,
    required this.maxSelection,
    required this.isRequired,
    required this.selectionType,
    required this.isActive,
  });

  @override
  List<Object?> get props => [id, nameAr, nameEn, minSelection, maxSelection, isRequired, selectionType, isActive];

}