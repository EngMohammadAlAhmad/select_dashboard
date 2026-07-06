import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:select_dashboard/core/params/taxes/create_tax_rule_params.dart';
import 'package:select_dashboard/core/params/taxes/update_tax_rule_params.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/custom_text_field.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/catalog/main_category_entity.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/catalog_bloc/catalog_bloc.dart';
import 'package:select_dashboard/features/taxes/domain/entities/tax_rule_entity.dart';
import 'package:select_dashboard/features/taxes/presentation/blocs/tax/tax_bloc.dart';

class AddTaxRuleDialog extends StatefulWidget {
  final int restaurantId;
  final int taxTypeId;
  final TaxRuleEntity? existingRule;

  const AddTaxRuleDialog({
    super.key,
    required this.restaurantId,
    required this.taxTypeId,
    this.existingRule,
  });

  @override
  State<AddTaxRuleDialog> createState() => _AddTaxRuleDialogState();
}

class _AddTaxRuleDialogState extends State<AddTaxRuleDialog> {
  int _currentStep = 0;

  // Step 1 - Rule Details
  final TextEditingController _rateController = TextEditingController();
  DateTimeRange? _selectedDateRange;
  bool _isActive = true;

  // Step 2 - Category Selection
  bool _appliesToAllItems = true;
  int? _selectedCategoryId;
  List<MainCategoryEntity> _categories = [];
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _initializeFromExisting();
    _searchController.addListener(_onSearchChanged);
  }

  void _initializeFromExisting() {
    if (widget.existingRule != null) {
      final rule = widget.existingRule!;
      _rateController.text = rule.rate;
      _isActive = rule.isActive;
      _appliesToAllItems = rule.appliesToAllItems;
      _selectedCategoryId = rule.categoryId;

      try {
        final fromDate = DateTime.parse(rule.availableFrom);
        final untilDate = DateTime.parse(rule.availableUntil);
        _selectedDateRange = DateTimeRange(start: fromDate, end: untilDate);
      } catch (e) {
        // Handle parse error
      }
    }
  }

  @override
  void dispose() {
    _rateController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
    });
  }

  List<MainCategoryEntity> _getFilteredCategories() {
    if (_searchQuery.isEmpty) return _categories;
    return _categories.where((category) {
      return category.name.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  bool _isStep1Valid() {
    return _rateController.text.trim().isNotEmpty &&
        _selectedDateRange != null;
  }

  void _fetchCategories() {
    context.read<CatalogBloc>().add(
      GetAllCategoriesEvent(restaurantId: widget.restaurantId),
    );
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: _selectedDateRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDateRange = picked;
      });
    }
  }

  void _saveTaxRule() {
    if (_selectedDateRange == null) return;

    final dateFormat = DateFormat('yyyy-MM-dd');

    if (widget.existingRule != null) {
      final params = UpdateTaxRuleParams(
        id: widget.existingRule!.id,
        taxTypeId: widget.taxTypeId,
        rate: num.parse(_rateController.text.trim()),
        availableFrom: dateFormat.format(_selectedDateRange!.start),
        availableUntil: dateFormat.format(_selectedDateRange!.end),
        isActive: _isActive,
      );
      context.read<TaxBloc>().add(
        UpdateTaxRuleEvent(
          params: params,
          restaurantId: widget.restaurantId,
        ),
      );
    } else {
      final params = CreateTaxRuleParams(
        restaurantId: widget.restaurantId,
        taxTypeId: widget.taxTypeId,
        rate: num.parse(_rateController.text.trim()),
        categoryId: _appliesToAllItems ? null : _selectedCategoryId!,
        availableFrom: dateFormat.format(_selectedDateRange!.start),
        availableUntil: dateFormat.format(_selectedDateRange!.end),
        appliesToAllItems: _appliesToAllItems,
        isActive: _isActive,
        createdBy: 1, // TODO: Get actual user ID from auth
      );
      /*print('************************');
      print(params.restaurantId);
      print(params.taxTypeId);
      print(_rateController.text.trim());
      print(_selectedCategoryId);
      print(dateFormat.format(_selectedDateRange!.start));
      print(dateFormat.format(_selectedDateRange!.end));
      print(_appliesToAllItems);
      print(_isActive);*/
      context.read<TaxBloc>().add(
        CreateTaxRuleEvent(
          params: params,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<CatalogBloc, BaseState<dynamic>>(
          listener: (context, state) {
            if (state.isSuccess && state.data is List<MainCategoryEntity>) {
              setState(() {
                _categories = state.data as List<MainCategoryEntity>;
              });
            }
          },
        ),
        BlocListener<TaxBloc, BaseState<dynamic>>(
          listener: (context, state) {
            if (state.isSuccess) {
              SnackbarService.showSuccess(context, message: state.message ?? 'success'.tr());
              Navigator.of(context).pop({'success': true});
            } else if (state.isError) {
              SnackbarService.showError(context, message: state.message ?? 'failedToSaveTaxRule'.tr());
            }
          },
        ),
      ],
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.overMedium),
        child: Container(
          width: 600.0,
          height: 700.0,
          padding: const EdgeInsets.all(24),
          child: Column(
            spacing: 5.0,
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
    final isEdit = widget.existingRule != null;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          isEdit ? 'editTaxRule'.tr() : 'newTaxRule'.tr(),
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
        _buildStepItem(1, 'ruleDetails'.tr(), _currentStep >= 0),
        SizedBox(width: 50.0, child: const Divider(indent: 10.0, endIndent: 10.0)),
        _buildStepItem(2, 'applicationScope'.tr(), _currentStep >= 1),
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
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
            color: isActive ? AppColors.secondary : Colors.grey,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildStep1() {
    return SingleChildScrollView(
      child: Column(
        spacing: 20.0,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTextField(
            label: 'taxLabel'.tr(),
            hint: 'taxHint'.tr(),
            controller: _rateController,
            keyboardType: TextInputType.number,
            allowTwoDecimalPlaces: true,
          ),
          _buildDateRangePicker(),
          _buildActiveToggle(),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType? keyboardType,
    bool? allowTwoDecimalPlaces,
  }) {
    return Column(
      spacing: 8.0,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.titleSmall!.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        CustomTextField(
          controller: controller,
          hintText: hint,
          keyboardType: keyboardType,
          allowTwoDecimalPlaces: allowTwoDecimalPlaces,
        ),
      ],
    );
  }

  Widget _buildDateRangePicker() {
    final dateFormat = DateFormat('MMM dd, yyyy');

    return Column(
      spacing: 8.0,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'availabilityPeriod'.tr(),
          style: Theme.of(context).textTheme.titleSmall!.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        InkWell(
          onTap: () => _selectDateRange(context),
          borderRadius: AppRadius.medium,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: AppRadius.medium,
              color: Colors.grey[50],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: _selectedDateRange != null
                      ? Row(
                    children: [
                      Icon(Icons.calendar_today, size: 18.0, color: AppColors.primary),
                      const SizedBox(width: 12.0),
                      Expanded(
                        child: Text(
                          '${dateFormat.format(_selectedDateRange!.start)} - ${dateFormat.format(_selectedDateRange!.end)}',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[800],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  )
                      : Row(
                    children: [
                      Icon(Icons.calendar_today, size: 18.0, color: Colors.grey[400]),
                      const SizedBox(width: 12.0),
                      Text(
                        'selectDateRange'.tr(),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[400],
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActiveToggle() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.05),
        borderRadius: AppRadius.medium,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'activeStatus'.tr(),
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'enableRuleHint'.tr(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          Switch(
            value: _isActive,
            onChanged: (value) => setState(() => _isActive = value),
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.secondary,
          ),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    final filteredCategories = _getFilteredCategories();
    return Column(
      spacing: 5.0,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'applicationScopeHint'.tr(),
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        _buildApplicationScopeOptions(),
        if (!_appliesToAllItems) ...[
          const SizedBox(height: 8.0),
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'searchCategories'.tr(),
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: AppRadius.small,
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 8.0),
          Expanded(
            child: _categories.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : filteredCategories.isEmpty
                ? Center(
              child: Text(
                'noCategoriesFound'.tr(),
                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  color: Colors.grey,
                ),
              ),
            ) : ListView.builder(
              itemCount: filteredCategories.length,
              itemBuilder: (context, index) {
                return _buildCategoryTile(filteredCategories[index]);
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildApplicationScopeOptions() {
    return Row(
      children: [
        Expanded(child: _buildScopeCard(true)),
        const SizedBox(width: 16.0),
        Expanded(child: _buildScopeCard(false)),
      ],
    );
  }

  Widget _buildScopeCard(bool isAllItems) {
    final isSelected = _appliesToAllItems == isAllItems;
    final title = isAllItems ? 'allItems'.tr() : 'specificCategory'.tr();
    final subtitle = isAllItems
        ? 'applyToAll'.tr()
        : 'applyToOne'.tr();
    final icon = isAllItems ? Icons.widgets : Icons.category;

    return GestureDetector(
      onTap: () {
        setState(() {
          _appliesToAllItems = isAllItems;
          if (isAllItems) {
            _selectedCategoryId = null;
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.secondary : Colors.grey[100],
          borderRadius: AppRadius.medium,
          border: Border.all(
            color: isSelected ? AppColors.secondary : Colors.grey[300]!,
            width: 2.0,
          ),
        ),
        child: Column(
          spacing: 8.0,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: 8.0,
              children: [
                Icon(
                  icon,
                  color: isSelected
                      ? Colors.white
                      : AppColors.secondary.withValues(alpha: 0.5),
                  size: 24.0,
                ),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? Colors.white.withValues(alpha: 0.9)
                          : AppColors.secondary.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ],
            ),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.9)
                    : AppColors.secondary.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTile(MainCategoryEntity category) {
    final isSelected = _selectedCategoryId == category.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 8.0),
      decoration: BoxDecoration(
        border: Border.all(
          color: isSelected ? AppColors.primary : Colors.grey[300]!,
          width: isSelected ? 2.0 : 1.0,
        ),
        borderRadius: AppRadius.small,
        color: isSelected
            ? AppColors.primary.withValues(alpha: 0.08)
            : Colors.white,
      ),
      child: ListTile(
        onTap: () {
          setState(() {
            _selectedCategoryId = category.id;
          });
        },
        leading: Container(
          width: 40.0,
          height: 40.0,
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.2)
                : Colors.grey[100],
            borderRadius: AppRadius.small,
          ),
          child: Icon(
            Icons.category,
            color: isSelected ? AppColors.primary : Colors.grey[600],
            size: 20.0,
          ),
        ),
        title: Text(
          category.name,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? AppColors.primary : Colors.grey[800],
          ),
        ),
        subtitle: Text(
          '${category.itemsCount} items',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        trailing: isSelected
            ? Icon(Icons.check_circle, color: AppColors.primary)
            : Icon(Icons.radio_button_unchecked, color: Colors.grey[400]),
      ),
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
                _fetchCategories();
              } : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary500,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: AppRadius.small,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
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
      return BlocBuilder<TaxBloc, BaseState<dynamic>>(
        builder: (context, state) {
          final isLoading = state.isLoading;
          final canSave = _appliesToAllItems || _selectedCategoryId != null;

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
                    mainAxisAlignment: MainAxisAlignment.center,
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
                  onPressed: (isLoading || !canSave) ? null : _saveTaxRule,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary500,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.small,
                    ),
                  ),
                  child: isLoading ? const SizedBox(
                    height: 20.0,
                    width: 20.0,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.0,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ): Text('saveRule'.tr()),
                ),
              ),
            ],
          );
        },
      );
    }
  }
}