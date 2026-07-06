class ComboStep {
  final int? id;
  int stepNumber;
  String nameEn;
  String nameAr;
  int minSelection;
  int maxSelection;
  List<ComboStepItem> items;

  ComboStep({
    this.id,
    required this.stepNumber,
    required this.nameEn,
    required this.nameAr,
    required this.minSelection,
    required this.maxSelection,
    required this.items,
  });
}

class ComboStepItem {
  final int? id;
  final int menuItemId;
  String nameEn;
  String nameAr;
  final String originalPrice;
  final num extraPrice;
  int minQuantity;
  int maxQuantity;

  ComboStepItem({
    this.id,
    required this.menuItemId,
    required this.nameEn,
    required this.nameAr,
    required this.originalPrice,
    required this.extraPrice,
    required this.minQuantity,
    required this.maxQuantity,
  });
}

/// Model for selected item from dialog
class SelectedItem {
  final int id;
  final String nameEn;
  final String nameAr;
  final String price;

  SelectedItem({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.price,
  });
}