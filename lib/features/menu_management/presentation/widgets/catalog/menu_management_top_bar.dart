import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/catalog/main_category_entity.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/menu_type_selector.dart';

class MenuManagementTopBar extends StatelessWidget {
  final String selectedView;
  final void Function(String, int?) onViewChanged;
  final MainCategoryEntity? selectedCategory;
  final bool isCategoryActive;
  final ValueChanged<bool> onToggleCategoryActive;

  const MenuManagementTopBar({
    super.key,
    required this.selectedView,
    required this.onViewChanged,
    required this.selectedCategory,
    required this.isCategoryActive,
    required this.onToggleCategoryActive,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        MenuTypeSelector(
          selectedView: selectedView,
          onChanged: onViewChanged,
        ),
        const Spacer(),
        if (selectedView == 'catalog'.tr() && selectedCategory != null) ...[
          Text(
            'categoryAvailability'.tr(),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Transform.scale(
            scale: 0.8,
            child: Switch(
              value: isCategoryActive,
              onChanged: onToggleCategoryActive,
              activeThumbColor: Theme.of(context).colorScheme.surface,
              activeTrackColor: Theme.of(context).colorScheme.secondary,
            ),
          ),
        ],
      ],
    );
  }
}