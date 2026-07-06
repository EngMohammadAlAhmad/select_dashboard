import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:select_dashboard/core/enums/request_state.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/error_widget.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';
import 'package:select_dashboard/features/restaurants/presentation/cubits/selected_restaurant_cubit.dart';
import 'package:select_dashboard/features/taxes/domain/entities/tax_type_entity.dart';
import 'package:select_dashboard/features/taxes/presentation/blocs/tax/tax_bloc.dart';
import 'package:select_dashboard/features/taxes/presentation/widgets/create_tax_type_dialog.dart';
import 'package:select_dashboard/features/taxes/presentation/widgets/tax_card.dart';

class TaxesScreen extends StatefulWidget {
  const TaxesScreen({super.key});

  @override
  State<TaxesScreen> createState() => _TaxesScreenState();
}

class _TaxesScreenState extends State<TaxesScreen> {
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
      _fetchAllTaxTypes();
    }
  }

  void _fetchAllTaxTypes() {
    if (_currentRestaurantId == null) return;
    context.read<TaxBloc>().add(
      GetAllTaxTypesEvent(restaurantId: _currentRestaurantId!),
    );
  }

  void _onRestaurantChanged(RestaurantEntity? restaurant) {
    if (restaurant?.id != null && restaurant!.id != _currentRestaurantId) {
      setState(() {
        _currentRestaurantId = restaurant.id;
        _searchQuery = '';
        _searchController.clear();
      });
      _fetchAllTaxTypes();
    }
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
    });
  }

  List<TaxTypeEntity> _filterTaxTypes(List<TaxTypeEntity> taxTypes) {
    if (_searchQuery.isEmpty) return taxTypes;
    return taxTypes.where((tax) {
      return tax.name_en.toLowerCase().contains(_searchQuery) ||
          tax.name_ar.toLowerCase().contains(_searchQuery) ||
          (tax.code.toLowerCase().contains(_searchQuery));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SelectedRestaurantCubit, RestaurantEntity?>(
      listener: (context, restaurant) => _onRestaurantChanged(restaurant),
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        body: BlocBuilder<TaxBloc, BaseState<dynamic>>(
          builder: (context, state) {
            if (state.requestStatus == RequestStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.requestStatus == RequestStatus.error) {
              return GeneralErrorWidget(
                message: state.message ?? 'errorOccurred'.tr(),
                onRetry: _fetchAllTaxTypes,
              );
            }

            List<TaxTypeEntity> allTaxTypes = [];
            if (state.data is List<TaxTypeEntity>) {
              allTaxTypes = state.data as List<TaxTypeEntity>;
            }

            final taxTypes = _filterTaxTypes(allTaxTypes);

            return Column(
              children: [
                _buildHeader(context),
                _buildFilterBar(context, taxTypes.length, allTaxTypes.length),
                _buildTaxList(context, taxTypes, allTaxTypes.isEmpty),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const .fromLTRB(20.0, 10.0, 20.0, 0.0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10.0,
            offset: const Offset(0.0, 2.0),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: .spaceBetween,
        children: [
          Column(
            crossAxisAlignment: .start,
            children: [
              Text('taxTypes'.tr(), style: Theme.of(context).textTheme.displayLarge!.copyWith(color: AppColors.secondary)),
              const SizedBox(height: 4.0),
              Text(
                'manageTaxes'.tr(),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.add, size: 18.0),
            onPressed: _openAddTaxDialog,
            label: Text('addTaxType'.tr()),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary500,
              foregroundColor: Colors.white,
              padding: const .symmetric(horizontal: 20.0, vertical: 12.0),
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.medium,
              ),
              elevation: 0.0,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openAddTaxDialog() async {
    if (_currentRestaurantId == null) return;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<TaxBloc>(),
        child: CreateTaxTypeDialog(
          restaurantId: _currentRestaurantId!,
        ),
      ),
    );

    if (result != null && mounted) {
      //final isSuccess = result['success'] as bool? ?? false;
      final message = result['message'] as String? ?? 'success'.tr();

      SnackbarService.showSuccess(
        context,
        message: message,
        title: 'createTaxType'.tr(),
      );
    }
  }

  Widget _buildFilterBar(BuildContext context, int visibleCount, int totalCount) {
    return Container(
      padding: const .symmetric(horizontal: 24.0, vertical: 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 1.0),
        ),
      ),
      child: Row(
        children: [
          // Count Badge
          Container(
            padding: const .symmetric(horizontal: 14.0, vertical: 8.0),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.1),
              borderRadius: AppRadius.medium,
            ),
            child: Row(
              children: [
                Icon(Icons.receipt_long, size: 18.0, color: AppColors.secondary),
                const SizedBox(width: 8),
                Text(
                  '$visibleCount ${'of'.tr()} $totalCount',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.secondary,
                    fontWeight: .w600,
                  ),
                ),
              ],
            ),
          ),

          const Spacer(),

          // Search Field (responsive)
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 600) {
                return IconButton(
                  icon: Icon(Icons.search, color: Colors.grey[600]),
                  onPressed: () => _showSearchDialog(context),
                  tooltip: 'search'.tr(),
                );
              }
              return SizedBox(
                width: 300.0,
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'searchTaxes'.tr(),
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
                    contentPadding: const .symmetric(horizontal: 16.0, vertical: 10.0),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showSearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('searchTaxTypes'.tr()),
        content: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'taxNameHint'.tr(),
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _searchController.clear();
              Navigator.pop(context);
            },
            child: Text('cancel'.tr()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: Text('search'.tr()),
          ),
        ],
      ),
    );
  }

  Widget _buildTaxList(BuildContext context, List<TaxTypeEntity> taxTypes, bool isEmpty) {
    if (isEmpty) {
      return _buildEmptyState(context);
    }

    if (taxTypes.isEmpty && _searchQuery.isNotEmpty) {
      return _buildNoResultsState(context);
    }

    return Expanded(
      child: Container(
        margin: const .all(24.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: AppRadius.large,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12.0,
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
                padding: .zero,
                itemCount: taxTypes.length,
                itemBuilder: (context, index) {
                  final taxType = taxTypes[index];
                  return TaxCard(
                    taxTypeEntity: taxType,
                    restaurantId: _currentRestaurantId!,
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
          mainAxisAlignment: .center,
          children: [
            Container(
              padding: const .all(24.0),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                shape: .circle,
              ),
              child: Icon(
                Icons.receipt_long_rounded,
                size: 56,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20.0),
            Text(
              'noTaxes'.tr(),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: .w600,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8.0),
            Text(
              'createTaxHint'.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: .center,
            ),
            const SizedBox(height: 28.0),
            ElevatedButton.icon(
              onPressed: _openAddTaxDialog,
              icon: const Icon(Icons.add, size: 18.0),
              label: Text('addTaxType'.tr()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary500,
                foregroundColor: Colors.white,
                padding: const .symmetric(horizontal: 24.0, vertical: 14.0),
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
          mainAxisAlignment: .center,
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
                fontWeight: .w600,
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
              label:  Text('clearSearch'.tr()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColumnHeaders(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final showCode = width > 900.0;
        final showActions = width > 750.0;
        final showCalculationType = width > 550.0;

        final headerStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: .w600,
          color: Colors.grey[600],
          letterSpacing: 0.3,
        );

        return Container(
          padding: const .symmetric(horizontal: 20.0, vertical: 14.0),
          color: Colors.grey[50],
          child: Row(
            children: [
              // Name Header
              Expanded(
                flex: _getNameFlex(showCalculationType),
                child: Text('name'.tr(), style: headerStyle),
              ),

              // Type of Tax Header
              if (showCalculationType) ...[
                const SizedBox(width: 16.0),
                Expanded(flex: 1, child: Text('type'.tr(), style: headerStyle)),
              ],

              // Code Header
              if (showCode) ...[
                const SizedBox(width: 16.0),
                Expanded(flex: 2, child: Text('code'.tr(), style: headerStyle)),
              ],

              // Status Header
              const SizedBox(width: 16.0),
              Expanded(flex: 2, child: Text('status'.tr(), style: headerStyle)),

              // Actions Header Spacer
              const SizedBox(width: 12.0),
              if (showActions)
                const Expanded(flex: 2, child: SizedBox()),
            ],
          ),
        );
      },
    );
  }

  // Must match the logic in TaxCard for consistent alignment
  int _getNameFlex(bool showCalculationType) => showCalculationType ? 3 : 4;
}