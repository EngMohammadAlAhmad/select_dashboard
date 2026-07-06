import 'package:flutter/material.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/catalog/menu_item_card.dart';

class MenuItemsGridSection extends StatelessWidget {
  final List<dynamic> items;
  final Function(dynamic item) onEdit;
  final Function(dynamic item) onCopy;
  final Function(dynamic item) onDelete;
  final Function(dynamic item, bool value) onAvailabilityChanged;

  const MenuItemsGridSection({
    super.key,
    required this.items,
    required this.onEdit,
    required this.onCopy,
    required this.onDelete,
    required this.onAvailabilityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = _calculateCrossAxisCount(constraints.maxWidth);

        return GridView.builder(
          padding: const .all(5.0),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: crossAxisCount == 1 ? 1.0 : 0.75,
            crossAxisSpacing: 10.0,
            mainAxisSpacing: 10.0,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return MenuItemCard(
              title: item.nameEn ?? '',
              description: item.descriptionEn ?? '',
              price: item.price ?? '0.0',
              imageUrl: item.image,
              isAvailable: item.isActive ?? true,
              crossAxiCount: crossAxisCount,
              width: constraints.maxWidth,
              onEdit: () => onEdit(item),
              onCopy: () => onCopy(item),
              onDelete: () => onDelete(item),
              onAvailabilityChanged: (value) => onAvailabilityChanged(item, value),
            );
          },
        );
      },
    );
  }

  int _calculateCrossAxisCount(double width) {
    if (width < 475.0) return 1;
    if (width < 550.0) return 2;
    if (width < 1200.0) return 3;
    if (width < 1400.0) return 4;
    return 5;
  }
}