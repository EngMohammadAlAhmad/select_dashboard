import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/catalog/main_category_entity.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/catalog/inactive_category_overlay.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/catalog/menu_empty_state_widget.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/catalog/menu_item_grid_section.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/catalog/menu_item_header.dart';

class MenuItemsSection extends StatelessWidget {
  final BaseState<dynamic> state;
  final List<MainCategoryEntity> categories;
  final int? selectedCategoryId;
  final List<dynamic> cachedItems;
  final bool isCategoryActive;
  final VoidCallback? onAddNewItem;
  final void Function(dynamic) onDeleteItem;
  final void Function(dynamic, bool) onToggleItemActive;

  const MenuItemsSection({
    super.key,
    required this.state,
    required this.categories,
    required this.selectedCategoryId,
    required this.cachedItems,
    required this.isCategoryActive,
    required this.onAddNewItem,
    required this.onDeleteItem,
    required this.onToggleItemActive,
  });

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return _buildHeaderWithContent(
        isEnabled: false,
        content: MenuEmptyStateWidget(
          icon: Icons.no_food_outlined,
          title: 'noCategories'.tr(),
          subtitle: 'startAddCategory'.tr(),
        ),
      );
    }

    if (selectedCategoryId == null) {
      return _buildHeaderWithContent(
        isEnabled: false,
        content: MenuEmptyStateWidget(
          icon: Icons.fastfood,
          title: 'selectCategory'.tr(),
          subtitle: 'chooseCategory'.tr(),
        ),
      );
    }

    final isLoadingItems = state.isLoading && state.data is! List<MainCategoryEntity>;
    final hasItems = cachedItems.isNotEmpty;

    return _buildHeaderWithContent(
      isEnabled: isCategoryActive,
      content: Stack(
        children: [
          isLoadingItems
              ? const Center(child: CircularProgressIndicator())
              : hasItems
              ? MenuItemsGridSection(
            items: cachedItems,
            onEdit: (item) => print('Edit: ${item.nameAr}'),
            onCopy: (item) => print('Copy: ${item.nameAr}'),
            onDelete: onDeleteItem,
            onAvailabilityChanged: onToggleItemActive,
          )
              : MenuEmptyStateWidget(
            icon: Icons.fastfood_outlined,
            title: 'noItems'.tr(),
            subtitle: 'noItemsHint'.tr(),
          ),
          if (!isCategoryActive) const InactiveCategoryOverlay(),
        ],
      ),
    );
  }

  Widget _buildHeaderWithContent({required bool isEnabled, required Widget content}) {
    return Column(
      children: [
        MenuItemsHeader(
          isEnabled: isEnabled,
          onAddNewItem: isEnabled ? onAddNewItem : null,
        ),
        const SizedBox(height: 5.0),
        Expanded(child: content),
      ],
    );
  }
}