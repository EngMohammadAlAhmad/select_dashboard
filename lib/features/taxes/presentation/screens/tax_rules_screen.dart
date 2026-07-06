import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:select_dashboard/core/enums/request_state.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/error_widget.dart';
import 'package:select_dashboard/features/restaurants/presentation/cubits/selected_restaurant_cubit.dart';
import 'package:select_dashboard/features/taxes/domain/entities/tax_rule_entity.dart';
import 'package:select_dashboard/features/taxes/presentation/blocs/tax/tax_bloc.dart';
import 'package:select_dashboard/features/taxes/presentation/widgets/add_tax_rule_dialog.dart';
import 'package:select_dashboard/features/taxes/presentation/widgets/tax_rule_card.dart';

class TaxRulesScreen extends StatefulWidget {
  final int taxTypeId;
  final String taxTypeName;

  const TaxRulesScreen({
    super.key,
    required this.taxTypeId,
    required this.taxTypeName,
  });

  @override
  State<TaxRulesScreen> createState() => _TaxRulesScreenState();
}

class _TaxRulesScreenState extends State<TaxRulesScreen> {
  int? _currentRestaurantId;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _initializeRestaurant();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _initializeRestaurant() {
    final restaurant = context.read<SelectedRestaurantCubit>().state;
    if (restaurant?.id != null) {
      _currentRestaurantId = restaurant!.id;
      _fetchAllTaxRules();
    }
  }

  void _fetchAllTaxRules() {
    if (_currentRestaurantId == null) return;
    context.read<TaxBloc>().add(
      GetAllTaxRulesEvent(
        restaurantId: _currentRestaurantId!,
        taxTypeId: widget.taxTypeId,
      ),
    );
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
    });
  }

  List<TaxRuleEntity> _filterTaxRules(List<TaxRuleEntity> rules) {
    if (_searchQuery.isEmpty) return rules;
    return rules.where((rule) {
      return rule.rate.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //backgroundColor: Colors.grey[50],
      body: BlocBuilder<TaxBloc, BaseState<dynamic>>(
        builder: (context, state) {
          if (state.requestStatus == RequestStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.requestStatus == RequestStatus.error) {
            return GeneralErrorWidget(
              message: state.message ?? 'errorOccurred'.tr(),
              onRetry: _fetchAllTaxRules,
            );
          }

          // FIX: Check if the data is actually a List of TaxRuleEntity
          List<TaxRuleEntity> allRules = [];
          if (state.data is List<TaxRuleEntity>) {
            allRules = state.data as List<TaxRuleEntity>;
          }

          final rules = _filterTaxRules(allRules);

          return Column(
            children: [
              _buildHeader(context),
              _buildFilterBar(context, rules.length, allRules.length),
              _buildRulesList(context, rules, allRules.isEmpty),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const .fromLTRB(20.0, 10.0, 20.0, 0.0),

      child: Column(
        children: [
          // Back button row
          Row(
            children: [
              IconButton(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.secondary.withValues(alpha: 0.1),
                  foregroundColor: AppColors.secondary,
                ),
              ),
              const SizedBox(width: 12.0),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('taxRules'.tr(), style: Theme.of(context).textTheme.displayLarge!.copyWith(color: AppColors.secondary)),
                  Text(
                    '${'forKey'.tr()} ${widget.taxTypeName}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16.0),
          // Action buttons row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'taxRulesHint'.tr(),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add, size: 18.0),
                onPressed: _openAddRuleDialog,
                label: Text('addNewRule'.tr()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary500,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.medium,
                  ),
                  elevation: 0.0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _openAddRuleDialog() async {
    if (_currentRestaurantId == null) return;

    /*final result = */await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<TaxBloc>(),
        child: AddTaxRuleDialog(
          restaurantId: _currentRestaurantId!,
          taxTypeId: widget.taxTypeId,
        ),
      ),
    );
  }

  Widget _buildFilterBar(BuildContext context, int visibleCount, int totalCount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 1.0),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.1),
              borderRadius: AppRadius.medium,
            ),
            child: Row(
              children: [
                Icon(Icons.rule, size: 18.0, color: AppColors.secondary),
                const SizedBox(width: 8),
                Text(
                  '$visibleCount of $totalCount',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          SizedBox(
            width: 300.0,
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'searchRulesHint'.tr(),
                hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14.0),
                prefixIcon: Icon(Icons.search, color: Colors.grey[400], size: 20.0),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: Icon(Icons.clear, color: Colors.grey[400], size: 18.0),
                  onPressed: () {
                    _searchController.clear();
                    FocusScope.of(context).unfocus();
                  },
                ) : null,
                border: OutlineInputBorder(
                  borderRadius: AppRadius.medium,
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: AppRadius.medium,
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: AppRadius.medium,
                  borderSide: BorderSide(color: AppColors.primary, width: 1.5),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRulesList(BuildContext context, List<TaxRuleEntity> rules, bool isEmpty) {
    if (isEmpty) {
      return _buildEmptyState(context);
    }

    if (rules.isEmpty && _searchQuery.isNotEmpty) {
      return _buildNoResultsState(context);
    }

    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: AppRadius.large,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0.0, 4.0),
            ),
          ],
        ),
        child: Column(
          children: [
            _buildColumnHeaders(context),
            const Divider(height: 1.0, indent: 20.0, endIndent: 20.0),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: rules.length,
                itemBuilder: (context, index) {
                  final rule = rules[index];
                  return TaxRuleCard(
                    taxRuleEntity: rule,
                    restaurantId: _currentRestaurantId!,
                    taxTypeId: widget.taxTypeId,
                    onRefresh: _fetchAllTaxRules,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.rule_rounded,
                size: 56,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20.0),
            Text(
              'noRules'.tr(),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8.0),
            Text(
              'createRulesHint'.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28.0),
            ElevatedButton.icon(
              onPressed: _openAddRuleDialog,
              icon: const Icon(Icons.add, size: 18.0),
              label: Text('addNewRule'.tr()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary500,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 14.0),
                shape: RoundedRectangleBorder(borderRadius: AppRadius.medium),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResultsState(BuildContext context) {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 56.0,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16.0),
            Text(
              'noResults'.tr(),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8.0),
            Text(
              'tryAdjusting'.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
            ),
            const SizedBox(height: 20.0),
            TextButton.icon(
              onPressed: () {
                _searchController.clear();
                setState(() => _searchQuery = '');
              },
              icon: const Icon(Icons.clear, size: 18.0),
              label: Text('clearSearch'.tr()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColumnHeaders(BuildContext context) {
    final headerStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
      fontWeight: FontWeight.w600,
      color: Colors.grey[600],
      letterSpacing: 0.3,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
      color: Colors.grey[50],
      child: Row(
        children: [
          Expanded(flex: 2, child: Text('rate'.tr(), style: headerStyle)),
          const SizedBox(width: 16.0),
          Expanded(flex: 3, child: Text('appliesTo'.tr(), style: headerStyle)),
          const SizedBox(width: 16.0),
          Expanded(flex: 3, child: Text('availabilityPeriod'.tr(), style: headerStyle)),
          const SizedBox(width: 16.0),
          Expanded(flex: 2, child: Text('status'.tr(), style: headerStyle)),
          const SizedBox(width: 12.0),
          const Expanded(flex: 2, child: SizedBox()),
        ],
      ),
    );
  }
}