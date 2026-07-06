import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/themes/app_text_styles.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/catalog/main_category_entity.dart';

class CategoriesSidebar extends StatelessWidget {
  final List<MainCategoryEntity> categories;
  final int? selectedCategoryId;
  final Function(int categoryId) onCategorySelected;
  final VoidCallback onAddCategory;
  final ScrollController scrollController;

  const CategoriesSidebar({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onCategorySelected,
    required this.onAddCategory,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: AppRadius.overMedium,
        color: Theme.of(context).colorScheme.surface,
      ),
      width: 200.0,
      padding: const .symmetric(horizontal: 10.0, vertical: 5.0),
      margin: const EdgeInsetsDirectional.only(start: 10.0),
      child: Column(
        spacing: 5.0,
        children: [
          _buildHeader(context),
          Expanded(
            child: _buildCategoriesList(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: .spaceBetween,
      children: [
        Text(
          'categories'.tr(),
          style: AppTextStyles.heading2(context).copyWith(
            color: AppColors.secondary,
          ),
        ),
        IconButton(
          onPressed: onAddCategory,
          icon: const CircleAvatar(
            backgroundColor: AppColors.secondary,
            child: Icon(Icons.add),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoriesList() {
    return Scrollbar(
      controller: scrollController,
      thumbVisibility: true,
      child: ListView.builder(
        controller: scrollController,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selectedCategoryId == category.id;

          return CategoryCard(
            title: category.name,
            itemCount: category.itemsCount,
            isSelected: isSelected,
            isActive: category.isActive,
            onTap: () {
              if (category.id != null) {
                onCategorySelected(category.id!);
              }
            },
          );
        },
      ),
    );
  }
}

class CategoryCard extends StatelessWidget {
  final String title;
  final int itemCount;
  final bool isSelected;
  final bool isActive;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.title,
    required this.itemCount,
    this.isSelected = false,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.overMedium,
      child: Container(
        height: 45.0,
        padding: const .symmetric(horizontal: 10.0, vertical: 5.0),
        margin: const .only(bottom: 5.0),
        decoration: BoxDecoration(
          borderRadius: AppRadius.overMedium,
          color: isSelected
              ? AppColors.secondary
              : Colors.grey.withValues(alpha: 0.2),
        ),
        child: Row(
          mainAxisAlignment: .spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: isSelected ? .bold : .normal,
                  color: isSelected ? Colors.white : !isActive ? Colors.grey : null,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            CircleAvatar(
              backgroundColor: isSelected ? Colors.white38 : Colors.white,
              radius: 15.0,
              child: Text(
                itemCount.toString(),
                style: TextStyle(
                  color: isSelected ? Colors.white : !isActive ? Colors.grey : Colors.black,
                  fontSize: 12.0,
                  fontWeight: .bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}