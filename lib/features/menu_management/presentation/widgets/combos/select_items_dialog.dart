import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/menu_management/data/models/combos/combo_step_models.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/catalog/main_category_entity.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/catalog_bloc/catalog_bloc.dart';

class SelectItemsDialog extends StatefulWidget {
  final int restaurantId;
  final Function(List<SelectedItem>) onItemsSelected;
  final int maxAllowedSelection;
  final List<int> initialSelectedItemIds; // Add this field to track already selected items

  const SelectItemsDialog({
    super.key,
    required this.restaurantId,
    required this.onItemsSelected,
    required this.maxAllowedSelection,
    this.initialSelectedItemIds = const [], // Default to empty list
  });

  @override
  State<SelectItemsDialog> createState() => _SelectItemsDialogState();
}

class _SelectItemsDialogState extends State<SelectItemsDialog> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  List<MainCategoryEntity> _categories = [];
  final Map<int, List<dynamic>> _categoryItems = {};
  final Map<int, bool> _expandedCategories = {};
  final Map<int, bool> _loadingCategories = {};

  final Set<int> _selectedItemIds = {};
  final Map<int, SelectedItem> _selectedItemsMap = {};

  @override
  void initState() {
    super.initState();
    // Pre-populate the selected IDs list so the total count is instantly correct
    _selectedItemIds.addAll(widget.initialSelectedItemIds);
    _fetchCategories();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _fetchCategories() {
    context.read<CatalogBloc>().add(
      GetAllCategoriesEvent(restaurantId: widget.restaurantId),
    );
  }

  void _fetchCategoryItems(int categoryId) {
    setState(() {
      _loadingCategories[categoryId] = true;
    });

    context.read<CatalogBloc>().add(
      GetItemsByCategoryEvent(
        categoryId: categoryId,
        restaurantId: widget.restaurantId,
      ),
    );
  }

  void _toggleCategoryExpansion(int categoryId) {
    final isExpanded = _expandedCategories[categoryId] ?? false;
    setState(() {
      _expandedCategories[categoryId] = !isExpanded;
    });
    if (!isExpanded && !_categoryItems.containsKey(categoryId)) {
      _fetchCategoryItems(categoryId);
    }
  }

  void _toggleItem(int itemId, dynamic item, bool? value) {
    setState(() {
      if (value == true) {
        // The check now catches items already on the screen + new choices combined!
        if (_selectedItemIds.length >= widget.maxAllowedSelection) {
          ScaffoldMessenger.of(context).clearSnackBars();
          SnackbarService.showWarning(context, message: '${'maxLimitSelectionMsg'.tr()} ${widget.maxAllowedSelection} ${'items'.tr()}.');
          return;
        }

        _selectedItemIds.add(itemId);
        _selectedItemsMap[itemId] = SelectedItem(
          id: itemId,
          nameEn: item.nameEn ?? '',
          nameAr: item.nameAr ?? '',
          price: item.price?.toString() ?? '0',
        );
      } else {
        _selectedItemIds.remove(itemId);
        _selectedItemsMap.remove(itemId);
      }
    });
  }

  void _confirmSelection() {
    // Filter out items that were already present on the parent screen so we don't return duplicates
    final newlySelected = _selectedItemsMap.values
        .where((item) => !widget.initialSelectedItemIds.contains(item.id))
        .toList();

    widget.onItemsSelected(newlySelected);
    Navigator.of(context).pop();
  }

  List<MainCategoryEntity> _getFilteredCategories() {
    if (_searchQuery.isEmpty) return _categories;
    return _categories.where((category) {
      final matchesCategory = category.name.toLowerCase().contains(_searchQuery.toLowerCase());
      if (matchesCategory) return true;
      final items = _categoryItems[category.id] ?? [];
      return items.any((item) =>
      (item.nameEn ?? '').toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (item.nameAr ?? '').contains(_searchQuery));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CatalogBloc, BaseState<dynamic>>(
      listener: (context, state) {
        if (state.isSuccess && state.data is List<MainCategoryEntity>) {
          setState(() {
            _categories = state.data as List<MainCategoryEntity>;
          });
        }
        if (state.isSuccess && state.data is List && state.data is! List<MainCategoryEntity>) {
          for (var categoryId in _loadingCategories.keys.toList()) {
            if (_loadingCategories[categoryId] == true) {
              setState(() {
                _categoryItems[categoryId] = state.data as List<dynamic>;
                _loadingCategories[categoryId] = false;
              });
              break;
            }
          }
        }
      },
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.overMedium),
        child: Container(
          width: 600.0,
          height: 700.0,
          padding: const .all(24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: .spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        'selectMenuItems'.tr(),
                        style: Theme.of(context).textTheme.displayMedium!.copyWith(
                          color: AppColors.secondary,
                        ),
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        '${'limit'.tr()}: ${_selectedItemIds.length} / ${widget.maxAllowedSelection} ${'itemsSelected'.tr()}',
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: AppColors.secondaryTextLight,
                        ),
                      ),
                    ],
                  ),
                  CircleAvatar(
                    backgroundColor: AppColors.secondary.withValues(alpha: 0.05),
                    child: IconButton(
                      icon: const Icon(Icons.close, color: AppColors.secondaryTextLight),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'searchItems'.tr(),
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: AppColors.surfaceLight,
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.small,
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _categories.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                  itemCount: _getFilteredCategories().length,
                  itemBuilder: (context, index) {
                    return _buildCategoryGroup(_getFilteredCategories()[index]);
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadius.small,
                        ),
                      ),
                      child: Text('cancel'.tr()),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      // Enable confirm if items are matched, adjusting to check overall item changes
                      onPressed: _confirmSelection,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadius.small,
                        ),
                      ),
                      child: Text('confirmSelection'.tr()),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryGroup(MainCategoryEntity category) {
    final isExpanded = _expandedCategories[category.id] ?? false;
    final isLoading = _loadingCategories[category.id] ?? false;
    final items = _categoryItems[category.id] ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderLight),
        borderRadius: AppRadius.small,
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => _toggleCategoryExpansion(category.id!),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.name,
                          style: Theme.of(context).textTheme.titleMedium!.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (items.isNotEmpty)
                          Text(
                            '${items.length} items',
                            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                              color: AppColors.secondaryTextLight,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: AppColors.secondaryTextLight,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            const Divider(height: 1),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.all(24.0),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  'No items in this category',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: AppColors.secondaryTextLight,
                  ),
                ),
              )
            else
              ...items.map((item) => _buildItemTile(item)),
          ],
        ],
      ),
    );
  }

  Widget _buildItemTile(dynamic item) {
    final isSelected = _selectedItemIds.contains(item.id);
    return CheckboxListTile(
      value: isSelected,
      onChanged: (value) => _toggleItem(item.id, item, value),
      title: Text(item.nameEn ?? 'Unknown Item'),
      subtitle: item.nameAr != null ? Text(item.nameAr) : null,
      activeColor: AppColors.primary,
      controlAffinity: ListTileControlAffinity.leading,
      dense: true,
    );
  }
}