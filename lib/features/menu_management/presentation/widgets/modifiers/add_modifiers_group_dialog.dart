import 'dart:async';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:select_dashboard/core/params/menu_management/add_modifiers_group_params.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/custom_text_field.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/catalog/main_category_entity.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/catalog_bloc/catalog_bloc.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/modifier_bloc/modifier_bloc.dart';

class AddModifiersGroupDialog extends StatefulWidget {
  final int restaurantId;

  const AddModifiersGroupDialog({
    super.key,
    required this.restaurantId,
  });

  @override
  State<AddModifiersGroupDialog> createState() => _AddModifiersGroupDialogState();
}

class _AddModifiersGroupDialogState extends State<AddModifiersGroupDialog> {
  int _currentStep = 0;

  // Step 1 - Configuration
  final TextEditingController _nameEnController = TextEditingController();
  final TextEditingController _nameArController = TextEditingController();
  int _selectionType = 1; // 0 = single, 1 = multi
  bool _isRequired = false;
  int _minSelection = 0;
  int _maxSelection = 99;

  // Timers for continuous increment/decrement
  Timer? _minIncrementTimer;
  Timer? _minDecrementTimer;
  Timer? _maxIncrementTimer;
  Timer? _maxDecrementTimer;

  // Modifier options list
  final List<ModifierOption> _modifierOptions = [];

  // Adding new option
  final TextEditingController _optionNameEnController = TextEditingController();
  final TextEditingController _optionNameArController = TextEditingController();
  final TextEditingController _optionPriceController = TextEditingController();
  int? _editingIndex;

  // Step 2 - Linked Items
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Categories and items state
  List<MainCategoryEntity> _categories = [];
  final Map<int, List<dynamic>> _categoryItems = {}; // categoryId -> items list
  final Map<int, bool> _expandedCategories = {}; // categoryId -> expanded state
  final Map<int, bool> _loadingCategories = {}; // categoryId -> loading state

  // Selection state
  final Set<int> _selectedFullCategories = {}; // Category IDs selected entirely
  final Set<int> _selectedItemIds = {}; // Individual item IDs selected
  final Map<int, Set<int>> _categoryItemsMap = {}; // categoryId -> Set of item IDs in that category

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _nameEnController.dispose();
    _nameArController.dispose();
    _optionNameEnController.dispose();
    _optionNameArController.dispose();
    _optionPriceController.dispose();
    _searchController.dispose();

    // Dispose timers
    _minIncrementTimer?.cancel();
    _minDecrementTimer?.cancel();
    _maxIncrementTimer?.cancel();
    _maxDecrementTimer?.cancel();

    super.dispose();
  }

  // ============== TIMER METHODS ==============

  void _startMinIncrement() {
    _incrementMin();
    _minIncrementTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      _incrementMin();
    });
  }

  void _stopMinIncrement() {
    _minIncrementTimer?.cancel();
    _minIncrementTimer = null;
  }

  void _startMinDecrement() {
    _decrementMin();
    _minDecrementTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      _decrementMin();
    });
  }

  void _stopMinDecrement() {
    _minDecrementTimer?.cancel();
    _minDecrementTimer = null;
  }

  void _startMaxIncrement() {
    _incrementMax();
    _maxIncrementTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      _incrementMax();
    });
  }

  void _stopMaxIncrement() {
    _maxIncrementTimer?.cancel();
    _maxIncrementTimer = null;
  }

  void _startMaxDecrement() {
    _decrementMax();
    _maxDecrementTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      _decrementMax();
    });
  }

  void _stopMaxDecrement() {
    _maxDecrementTimer?.cancel();
    _maxDecrementTimer = null;
  }

  void _incrementMin() {
    if (_minSelection < _maxSelection) {
      setState(() => _minSelection++);
    }
  }

  void _decrementMin() {
    if (_minSelection > 0) {
      setState(() => _minSelection--);
    }
  }

  void _incrementMax() {
    if (_maxSelection < 99) {
      setState(() => _maxSelection++);
    }
  }

  void _decrementMax() {
    if (_maxSelection > _minSelection) {
      setState(() => _maxSelection--);
    }
  }

  // ============== STEP 1 METHODS ==============

  bool _isStep1Valid() {
    return _nameEnController.text.trim().isNotEmpty &&
        _nameArController.text.trim().isNotEmpty &&
        _modifierOptions.isNotEmpty;
  }

  void _addOrUpdateOption() {
    if (_optionNameEnController.text.trim().isEmpty ||
        _optionNameArController.text.trim().isEmpty ||
        _optionPriceController.text.trim().isEmpty) {
      return;
    }

    final option = ModifierOption(
      nameEn: _optionNameEnController.text.trim(),
      nameAr: _optionNameArController.text.trim(),
      price: _optionPriceController.text.trim(),
    );

    setState(() {
      if (_editingIndex != null) {
        _modifierOptions[_editingIndex!] = option;
        _editingIndex = null;
      } else {
        _modifierOptions.add(option);
      }
      _clearOptionFields();
    });
  }

  void _clearOptionFields() {
    _optionNameEnController.clear();
    _optionNameArController.clear();
    _optionPriceController.clear();
  }

  void _editOption(int index) {
    setState(() {
      _editingIndex = index;
      _optionNameEnController.text = _modifierOptions[index].nameEn;
      _optionNameArController.text = _modifierOptions[index].nameAr;
      _optionPriceController.text = _modifierOptions[index].price;
    });
  }

  void _deleteOption(int index) {
    setState(() {
      _modifierOptions.removeAt(index);
      if (_editingIndex == index) {
        _editingIndex = null;
        _clearOptionFields();
      }
    });
  }

  // ============== STEP 2 METHODS ==============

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

    // Fetch items if expanding and not already loaded
    if (!isExpanded && !_categoryItems.containsKey(categoryId)) {
      _fetchCategoryItems(categoryId);
    }
  }

  void _toggleFullCategory(int categoryId, bool? value) {
    setState(() {
      if (value == true) {
        // Select full category
        _selectedFullCategories.add(categoryId);

        // Remove individual item selections for this category
        final itemIds = _categoryItemsMap[categoryId] ?? {};
        _selectedItemIds.removeAll(itemIds);
      } else {
        // Deselect full category
        _selectedFullCategories.remove(categoryId);

        // Also deselect all items in this category
        final itemIds = _categoryItemsMap[categoryId] ?? {};
        _selectedItemIds.removeAll(itemIds);
      }
    });
  }

  void _toggleItem(int categoryId, int itemId, bool? value) {
    setState(() {
      if (value == true) {
        _selectedItemIds.add(itemId);

        // Remove from full category selection if it was there
        _selectedFullCategories.remove(categoryId);
      } else {
        // If unchecking an item
        _selectedItemIds.remove(itemId);

        // If the full category was selected, we need to:
        // 1. Remove the category from full selection
        // 2. Add all OTHER items from this category to individual selections
        if (_selectedFullCategories.contains(categoryId)) {
          _selectedFullCategories.remove(categoryId);

          // Add all other items from this category except the unchecked one
          final categoryItemIds = _categoryItemsMap[categoryId] ?? {};
          for (var otherItemId in categoryItemIds) {
            if (otherItemId != itemId) {
              _selectedItemIds.add(otherItemId);
            }
          }
        }
      }
    });
  }

  CheckboxState _getCategoryCheckboxState(int categoryId) {
    // If full category is selected
    if (_selectedFullCategories.contains(categoryId)) {
      return CheckboxState.checked;
    }

    // Check if any items from this category are selected
    final categoryItemIds = _categoryItemsMap[categoryId] ?? {};
    if (categoryItemIds.isEmpty) {
      return CheckboxState.unchecked;
    }

    final selectedItemsInCategory = categoryItemIds.where(
          (itemId) => _selectedItemIds.contains(itemId),
    ).toSet();

    if (selectedItemsInCategory.isEmpty) {
      return CheckboxState.unchecked;
    } else if (selectedItemsInCategory.length == categoryItemIds.length) {
      return CheckboxState.checked;
    } else {
      return CheckboxState.indeterminate;
    }
  }

  List<MainCategoryEntity> _getFilteredCategories() {
    if (_searchQuery.isEmpty) return _categories;

    return _categories.where((category) {
      final matchesCategory = category.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          category.name.contains(_searchQuery);

      if (matchesCategory) return true;

      // Check if any items in this category match
      final items = _categoryItems[category.id] ?? [];
      return items.any((item) =>
      item.nameEn.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.nameAr.contains(_searchQuery));
    }).toList();
  }

  // ============== SAVE METHOD ==============

  void _saveModifierGroup() {
    // Build selection constraints (Made nullable)
    final SelectionConstraints? selectionConstraints;

    if (_selectionType == 0) {
      // Single select - don't include selection_constraints at all
      selectionConstraints = null;
    } else {
      // Multiple select
      selectionConstraints = SelectionConstraints(
        isRequired: _isRequired,
        minSelection: _minSelection,
        maxSelection: _maxSelection,
      );
    }

    // Build modifiers list
    final List<ModifierOption> modifiers = _modifierOptions.map((o) {
      return ModifierOption(
        nameEn: o.nameEn,
        nameAr: o.nameAr,
        price: o.price,
      );
    }).toList();

    // Build linked items
    final linkedItems = LinkedItems(
      fullCategories: _selectedFullCategories.toList(),
      specificItems: _selectedItemIds.toList(),
    );

    // Create params
    final params = AddModifiersGroupParams(
      restaurantId: widget.restaurantId,
      nameEn: _nameEnController.text.trim(),
      nameAr: _nameArController.text.trim(),
      selectionType: _selectionType,
      selectionConstraints: selectionConstraints,
      modifiers: modifiers,
      linkedItems: linkedItems,
    );

    // Dispatch event
    context.read<ModifierBloc>().add(
      AddModifiersGroupEvent(params: params),
    );
  }

  // ============== UI BUILD METHODS ==============

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // Existing CatalogBloc listener
        BlocListener<CatalogBloc, BaseState<dynamic>>(
          listener: (context, state) {
            // Handle categories fetched
            if (state.isSuccess && state.data is List<MainCategoryEntity>) {
              setState(() {
                _categories = state.data as List<MainCategoryEntity>;
              });
            }

            // Handle items fetched
            if (state.isSuccess && state.data is List && state.data is! List<MainCategoryEntity>) {
              // Find which category these items belong to
              for (var categoryId in _loadingCategories.keys.toList()) {
                if (_loadingCategories[categoryId] == true) {
                  setState(() {
                    _categoryItems[categoryId] = state.data as List<dynamic>;
                    _loadingCategories[categoryId] = false;

                    // Build item IDs set for this category
                    final itemIds = (state.data as List<dynamic>).map((item) => item.id as int).toSet();
                    _categoryItemsMap[categoryId] = itemIds;
                  });
                  break;
                }
              }
            }
          },
        ),

        // NEW: ModifiersBloc listener
        BlocListener<ModifierBloc, ModifierState>(
          listener: (context, state) {
            if (state is ModifiersGroupAddedState) {
              if (state.isSuccess) {
                SnackbarService.showSuccess(context, message: state.state.message ?? 'saveModifierGroup'.tr());
                Navigator.of(context).pop();
              } else if (state.isError) {
                SnackbarService.showError(context, message: state.errorMessage);
              }
            }
          },
        ),
      ],
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.overMedium),
        child: Container(
          width: 600.0,
          height: 700.0,
          padding: const .all(24),
          child: Column(
            spacing: 24.0,
            children: [
              _buildHeader(),
              _buildStepIndicator(),
              Expanded(
                child: _currentStep == 0 ? _buildStep1() : _buildStep2(),
              ),
              _buildButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: .spaceBetween,
      children: [
        Text(
          'newModifierGroup'.tr(),
          style: Theme.of(context).textTheme.displayMedium!.copyWith(
            color: AppColors.secondary,
          ),
        ),
        CircleAvatar(
          backgroundColor: AppColors.secondary.withValues(alpha: 0.05),
          child: IconButton(
            icon: const Icon(Icons.close, color: AppColors.secondaryTextLight),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );
  }

  Widget _buildStepIndicator() {
    return Row(
      children: [
        _buildStepItem(1, 'configuration'.tr(), _currentStep >= 0),
        SizedBox(width: 50.0, child: const Divider(indent: 10.0, endIndent: 10.0)),
        _buildStepItem(2, 'linkedItems'.tr(), _currentStep >= 1),
      ],
    );
  }

  Widget _buildStepItem(int step, String label, bool isActive) {
    return Row(
      children: [
        Container(
          width: 32.0,
          height: 32.0,
          decoration: BoxDecoration(
            color: isActive ? AppColors.secondary : Colors.grey[300],
            borderRadius: AppRadius.ordinary,
          ),
          child: Center(
            child: Text(
              '$step',
              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                color: isActive ? Colors.white : Colors.grey[600],
                fontWeight: .bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
            color: isActive ? AppColors.secondary : Colors.grey,
            fontWeight: isActive ? .bold : .normal,
          ),
        ),
      ],
    );
  }

  Widget _buildStep1() {
    return SingleChildScrollView(
      child: Column(
        spacing: 16.0,
        crossAxisAlignment: .start,
        children: [
          Row(
            spacing: 16.0,
            children: [
              Expanded(
                child: _buildTextField(
                  label: 'groupNameEn'.tr(),
                  hint: 'groupNameHintEn'.tr(),
                  controller: _nameEnController,
                ),
              ),
              Expanded(
                child: _buildTextField(
                  label: 'groupNameAr'.tr(),
                  hint: 'groupNameHintAr'.tr(),
                  controller: _nameArController,
                  textDirection: TextDirection.rtl,
                ),
              ),
            ],
          ),
          Text(
            'selectionHint'.tr(),
            style: Theme.of(context).textTheme.titleMedium!.copyWith(
              fontWeight: .bold,
            ),
          ),
          Row(
            children: [
              Expanded(child: _buildSelectionTypeCard(0)),
              const SizedBox(width: 16.0),
              Expanded(child: _buildSelectionTypeCard(1)),
            ],
          ),
          if (_selectionType == 1) ...[
            _buildRequiredToggle(),
          ],
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Text(
                'modifierOptions'.tr(),
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  fontWeight: .bold,
                ),
              ),
              Text(
                'dragToReorder'.tr(),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          ..._modifierOptions.asMap().entries.map((entry) {
            return _buildModifierOptionItem(entry.key, entry.value);
          }),
          _buildAddOptionRow(),
          _buildAddOptionButton(),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextDirection textDirection = TextDirection.ltr,
  }) {
    return Column(
      spacing: 8.0,
      crossAxisAlignment: .start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.titleSmall!.copyWith(
            fontWeight: .bold,
          ),
        ),
        CustomTextField(
          controller: controller,
          textDirection: textDirection,
          hintText: hint,
        ),
      ],
    );
  }

  Widget _buildSelectionTypeCard(int type) {
    final isSelected = _selectionType == type;
    final title = type == 0 ? 'pickOne'.tr() : 'pickMultiple'.tr();
    final subtitle = type == 0
        ? 'pickOneHint'.tr()
        : 'pickMultipleHint'.tr();

    return GestureDetector(
      onTap: () => setState(() => _selectionType = type),
      child: Container(
        padding: const .all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.secondary : Colors.grey[100],
          borderRadius: AppRadius.medium,
        ),
        child: Column(
          spacing: 8.0,
          crossAxisAlignment: .start,
          children: [
            Row(
              spacing: 8.0,
              children: [
                Icon(
                  type == 1 ? Icons.check_box : Icons.radio_button_checked,
                  color: isSelected ? Colors.white : AppColors.secondary.withValues(alpha: 0.5),
                ),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      fontWeight: .bold,
                      color: isSelected ? Colors.white.withValues(alpha: 0.9) : AppColors.secondary.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ],
            ),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: isSelected ? Colors.white.withValues(alpha: 0.9) : AppColors.secondary.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequiredToggle() {
    return Container(
      padding: const .all(10.0),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.05),
        borderRadius: AppRadius.medium,
      ),
      child: Row(
        spacing: 10.0,
        children: [
          Expanded(
            child: Row(
              children: [
                Transform.scale(
                  scale: 0.8,
                  child: Switch(
                    value: _isRequired,
                    onChanged: (value) => setState(() => _isRequired = value),
                    activeThumbColor: Theme.of(context).colorScheme.surface,
                    activeTrackColor: Theme.of(context).colorScheme.secondary,
                  ),
                ),
                Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      'required'.tr(),
                      style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        fontWeight: .bold,
                      ),
                    ),
                    Text(
                      'requiredHint'.tr(),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            height: 30.0,
            width: 30.0,
            child: VerticalDivider(color: AppColors.secondary.withValues(alpha: 0.2), thickness: 1.3),
          ),
          Expanded(child: _buildMinMaxSelectors()),
        ],
      ),
    );
  }

  Widget _buildMinMaxSelectors() {
    return Row(
      mainAxisAlignment: .spaceBetween,
      children: [
        _buildNumberSelector(
          label: 'Min',
          value: _minSelection,
          onIncrementStart: _startMinIncrement,
          onIncrementEnd: _stopMinIncrement,
          onDecrementStart: _startMinDecrement,
          onDecrementEnd: _stopMinDecrement,
        ),
        _buildNumberSelector(
          label: 'Max',
          value: _maxSelection,
          onIncrementStart: _startMaxIncrement,
          onIncrementEnd: _stopMaxIncrement,
          onDecrementStart: _startMaxDecrement,
          onDecrementEnd: _stopMaxDecrement,
        ),
      ],
    );
  }

  Widget _buildNumberSelector({
    required String label,
    required int value,
    required VoidCallback onIncrementStart,
    required VoidCallback onIncrementEnd,
    required VoidCallback onDecrementStart,
    required VoidCallback onDecrementEnd,
  }) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(
          '     $label',
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
            fontWeight: .bold,
            color: Colors.black87,
          ),
        ),
        Container(
          padding: const .symmetric(horizontal: 12.0, vertical: 8.0),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: AppRadius.small,
          ),
          child: Row(
            spacing: 5.0,
            mainAxisAlignment: .spaceBetween,
            children: [
              GestureDetector(
                onTapDown: (_) => onDecrementStart(),
                onTapUp: (_) => onDecrementEnd(),
                onTapCancel: onDecrementEnd,
                child: Container(
                  height: 30.0,
                  width: 30.0,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: AppRadius.small,
                  ),
                  child: const Icon(Icons.remove, size: 15.0),
                ),
              ),
              SizedBox(
                height: 25.0,
                width: 25.0,
                child: Center(
                  child: Text(
                    '$value',
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      fontWeight: .bold,
                      color: label == 'Max' ? Colors.grey[600] : null,
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTapDown: (_) => onIncrementStart(),
                onTapUp: (_) => onIncrementEnd(),
                onTapCancel: onIncrementEnd,
                child: Container(
                  height: 30.0,
                  width: 30.0,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: AppRadius.small,
                  ),
                  child: const Icon(Icons.add, size: 15.0),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildModifierOptionItem(int index, ModifierOption option) {
    return Padding(
      padding: const .symmetric(vertical: 10.0),
      child: Row(
        children: [
          Icon(Icons.drag_indicator, color: Colors.grey[400]),
          const SizedBox(width: 12.0),
          Expanded(
            child: Text(
              option.nameEn,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '+ ${option.price}  ',
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    fontWeight: .normal,
                  ),
                ),
                TextSpan(
                  text: 'syp'.tr(),
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 25.0),
          IconButton(
            icon: SvgPicture.asset('assets/icons/delete_button.svg', height: 35.0),
            onPressed: () => _deleteOption(index),
            padding: .zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 8.0),
          IconButton(
            icon: SvgPicture.asset('assets/icons/edit_button.svg', height: 35.0),
            onPressed: () => _editOption(index),
            padding: .zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildAddOptionRow() {
    return Row(
      children: [
        Icon(Icons.drag_indicator, color: Colors.grey[400]),
        Expanded(
          flex: 2,
          child: CustomTextField(
            controller: _optionNameEnController,
            hintText: 'optionNameHint'.tr(),
          ),
        ),
        const SizedBox(width: 5.0),
        Expanded(
          flex: 2,
          child: CustomTextField(
            controller: _optionNameArController,
            hintText: 'optionNameArHint'.tr(),
            //textDirection: TextDirection.rtl,
          ),
        ),
        const SizedBox(width: 5.0),
        Expanded(
          child: CustomTextField(
            controller: _optionPriceController,
            hintText: 'priceHint2'.tr(),
            horizontalContentPadding: 5.0,
            verticalContentPadding: 5.0,
            forPrice: true,
          ),
        ),
        const SizedBox(width: 5.0),
        IconButton(
          icon: Icon(
            Icons.check,
            color: Colors.green,
            size: 30.0,
          ),
          onPressed: _addOrUpdateOption,
          padding: .zero,
          constraints: const BoxConstraints(),
        ),
        const SizedBox(width: 10.0),
      ],
    );
  }

  Widget _buildAddOptionButton() {
    return OutlinedButton.icon(
      onPressed: () {
        setState(() {
          _editingIndex = null;
          _clearOptionFields();
        });
      },
      icon: const Icon(Icons.add),
      label: Text('addOption'.tr()),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.secondary,
        side: const BorderSide(color: AppColors.secondary, width: 2.0),
        minimumSize: const Size(double.infinity, 48.0),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.medium,
        ),
      ),
    );
  }

  Widget _buildStep2() {
    final filteredCategories = _getFilteredCategories();

    return Column(
      children: [
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _searchQuery = value),
          decoration: InputDecoration(
            hintText: 'searchItemHint'.tr(),
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.grey[100],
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
              : filteredCategories.isEmpty
              ? Center(
            child: Text(
              'noItemsOrCategories'.tr(),
              style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: Colors.grey,
              ),
            ),
          )
              : ListView.builder(
            itemCount: filteredCategories.length,
            itemBuilder: (context, index) {
              return _buildCategoryGroup(filteredCategories[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryGroup(MainCategoryEntity category) {
    final isExpanded = _expandedCategories[category.id] ?? false;
    final isLoading = _loadingCategories[category.id] ?? false;
    final items = _categoryItems[category.id] ?? [];
    final checkboxState = _getCategoryCheckboxState(category.id!);

    return Container(
      margin: const .only(bottom: 12.0),
      decoration: BoxDecoration(
        border: .all(color: Colors.grey[300]!),
        borderRadius: AppRadius.small,
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => _toggleCategoryExpansion(category.id!),
            child: Padding(
              padding: const .symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                children: [
                  _buildCategoryCheckbox(category.id!, checkboxState),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(
                          category.name,
                          style: Theme.of(context).textTheme.titleMedium!.copyWith(
                            fontWeight: .bold,
                          ),
                        ),
                        if (items.isNotEmpty)
                          Text(
                            '${items.length} ${'items'.tr()}',
                            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: Colors.grey[600],
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            const Divider(height: 1),
            if (isLoading)
              const Padding(
                padding: .all(24.0),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (items.isEmpty)
              Padding(
                padding: const .all(24.0),
                child: Text(
                  'noItemsHint'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Colors.grey,
                  ),
                ),
              )
            else
              ...items.map((item) => _buildItemTile(category.id!, item)),
          ],
        ],
      ),
    );
  }

  Widget _buildCategoryCheckbox(int categoryId, CheckboxState state) {
    return GestureDetector(
      onTap: () {
        if (state == CheckboxState.checked) {
          _toggleFullCategory(categoryId, false);
        } else {
          _toggleFullCategory(categoryId, true);
        }
      },
      child: Container(
        width: 24.0,
        height: 24.0,
        decoration: BoxDecoration(
          color: state == CheckboxState.unchecked ? Colors.transparent : AppColors.primary,
          border: .all(
            color: state == CheckboxState.unchecked ? Colors.grey[400]! : AppColors.primary,
            width: 2.0,
          ),
          borderRadius: AppRadius.mini,
        ),
        child: state == CheckboxState.checked
            ? const Icon(Icons.check, size: 18, color: Colors.white)
            : state == CheckboxState.indeterminate
            ? const Icon(Icons.remove, size: 18, color: Colors.white)
            : null,
      ),
    );
  }

  Widget _buildItemTile(int categoryId, dynamic item) {
    // Item is selected if:
    // 1. The full category is selected, OR
    // 2. This specific item is in the selected items list
    final isSelected = _selectedFullCategories.contains(categoryId) ||
        _selectedItemIds.contains(item.id);

    return CheckboxListTile(
      value: isSelected,
      onChanged: (value) => _toggleItem(categoryId, item.id, value),
      title: Text(item.nameEn ?? 'unknownItem'.tr()),
      subtitle: item.nameAr != null ? Text(item.nameAr) : null,
      activeColor: const Color(0xFFE85D2F),
      controlAffinity: ListTileControlAffinity.leading,
      dense: true,
    );
  }

  Widget _buildButtons() {
    if (_currentStep == 0) {
      return Row(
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
          const SizedBox(width: 16.0),
          Expanded(
            child: ElevatedButton(
              onPressed: _isStep1Valid()
                  ? () {
                setState(() => _currentStep = 1);
                // Fetch categories when moving to step 2
                _fetchCategories();
              }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE85D2F),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: AppRadius.small,
                ),
              ),
              child: Row(
                mainAxisAlignment: .center,
                children: [
                  Text('next'.tr()),
                  const SizedBox(width: 8.0),
                  const Icon(Icons.arrow_forward, size: 20),
                ],
              ),
            ),
          ),
        ],
      );
    } else {
      return BlocBuilder<ModifierBloc, ModifierState>(
        builder: (context, state) {
          final isLoading = state is ModifiersGroupAddedState && state.isLoading;

          return Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: isLoading ? null : () => setState(() => _currentStep = 0),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.small,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: .center,
                    children: [
                      const Icon(Icons.arrow_back, size: 20),
                      const SizedBox(width: 8.0),
                      Text('back'.tr()),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: ElevatedButton(
                  onPressed: isLoading ? null : _saveModifierGroup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE85D2F),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.small,
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                    height: 20.0,
                    width: 20.0,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.0,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                      : Text('saveModifierGroup'.tr()),
                ),
              ),
            ],
          );
        },
      );
    }
  }
}

// ============== MODEL CLASSES ==============

enum CheckboxState {
  checked,
  unchecked,
  indeterminate,
}