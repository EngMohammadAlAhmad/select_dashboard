/*
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:select_dashboard/core/routes/route_names.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/themes/app_text_styles.dart';
import 'package:select_dashboard/core/themes/app_button_styles.dart';
import 'package:select_dashboard/core/widgets/custom_snackbar_widget.dart';
import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';
import 'package:select_dashboard/features/restaurants/presentation/blocs/restaurant/restaurant_bloc.dart';
import 'package:select_dashboard/features/restaurants/presentation/blocs/restaurant_details/restaurant_details_bloc.dart';
import 'package:select_dashboard/features/restaurants/presentation/widgets/restaurant_dialog.dart';
import 'package:select_dashboard/features/restaurants/presentation/widgets/error_widget.dart';
import 'package:select_dashboard/features/restaurants/presentation/widgets/restaurant_card.dart';
import 'package:select_dashboard/features/restaurants/presentation/widgets/restaurant_shimmer_widget.dart';

class RestaurantsScreen extends StatefulWidget {
  const RestaurantsScreen({super.key});

  @override
  State<RestaurantsScreen> createState() => _RestaurantsScreenState();
}

class _RestaurantsScreenState extends State<RestaurantsScreen> {
  String _searchQuery = '';
  String _filterStatus = 'all'; // all, active, inactive

  @override
  void initState() {
    super.initState();
    context.read<RestaurantBloc>().add(GetAllRestaurantsEvent());
  }

  List<RestaurantEntity> _filterRestaurants(List<RestaurantEntity> restaurants) {
    return restaurants.where((restaurant) {
      // Search filter
      final matchesSearch = restaurant.name_en.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          restaurant.name_ar.contains(_searchQuery) ||
          restaurant.branchCode.toLowerCase().contains(_searchQuery.toLowerCase());

      // Status filter
      final matchesStatus = _filterStatus == 'all' ||
          (_filterStatus == 'active' && restaurant.isActive) ||
          (_filterStatus == 'inactive' && !restaurant.isActive);

      return matchesSearch && matchesStatus;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RestaurantDetailsBloc, BaseState<RestaurantEntity>>(
      listenWhen: (previous, current) {
        // Only listen when there's actually an update happening
        // Don't listen on initial load or when just fetching details
        return previous.isLoading && current.isSuccess && !current.isLoading;
      },
      listener: (context, state) {
        if (state.isSuccess && state.data!.id == 0 ) { // == 0 because i return when update a RestaurantEntity with id = 0 when the case is update or add , so to recognize the update or add case
          // Show success message
          showSnackbar(context);
          // Refresh restaurants list
          context.read<RestaurantBloc>().add(GetAllRestaurantsEvent());
        } else if (state.isError) {}
      },
      child: Scaffold(
        body: Column(
          children: [
            // Header Section
            _buildHeader(context),

            // Content
            Expanded(
              child: BlocBuilder<RestaurantBloc, BaseState<List<RestaurantEntity>>>(
                builder: (context, state) {
                  if (state.isLoading) {
                    return const RestaurantsLoadingState();
                  } else if (state.isError) {
                    return RestaurantsErrorWidget(
                      message: state.errorMessage,
                      onRetry: () {
                        context.read<RestaurantBloc>().add(GetAllRestaurantsEvent());
                      },
                    );
                  } else if (state.data == null || state.data!.isEmpty) {
                    return RestaurantsEmptyState(
                      onAddPressed: _handleAddRestaurant,
                    );
                  } else {
                    final filteredRestaurants = _filterRestaurants(state.data!);

                    if (filteredRestaurants.isEmpty) {
                      return _buildNoResultsFound();
                    }

                    return _buildListView(filteredRestaurants);
                  }
                },
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _handleAddRestaurant,
          icon: const Icon(Icons.add),
          label: Text('addRestaurant'.tr(), style: AppTextStyles.bodyMedium(context).copyWith(color: Colors.white)),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const .all(24.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF334155)
                : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          // Title and Stats
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Text(
                'restaurants'.tr(),
                style: AppTextStyles.heading1(context).copyWith(fontSize: 28),
              ),
              BlocBuilder<RestaurantBloc, BaseState<List<RestaurantEntity>>>(
                builder: (context, state) {
                  if (state.data != null) {
                    final activeCount = state.data!.where((r) => r.isActive).length;
                    return Text(
                      '$activeCount ${'active'.tr()} • ${state.data!.length} ${'total'.tr()}',
                      style: AppTextStyles.textSecondary(context),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
          // Search and Filters
          Row(
            children: [
              // Search Bar
              Expanded(
                flex: 2,
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'hintSearch'.tr(),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() => _searchQuery = '');
                      },
                    )
                        : null,
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                  },
                ),
              ),
              const SizedBox(width: 12),

              // Status Filter
              _buildFilterDropdown(context),
              const SizedBox(width: 12),

              // Refresh Button
              ElevatedButton.icon(
                onPressed: () {
                  context.read<RestaurantBloc>().add(GetAllRestaurantsEvent());
                },
                style: AppButtonStyles.secondary(context),
                icon: const Icon(Icons.refresh, size: 18),
                label: Text('refresh'.tr(), style: AppTextStyles.bodySmall(context).copyWith(fontWeight: .bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown(BuildContext context) {
    return Container(
      padding: const .symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        border: .all(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF334155)
              : const Color(0xFFE2E8F0),
        ),
        borderRadius: AppRadius.medium,
      ),
      child: DropdownButton<String>(
        value: _filterStatus,
        underline: const SizedBox.shrink(),
        icon: const Icon(Icons.arrow_drop_down),
        items: [
          DropdownMenuItem(value: 'all', child: Text('allStatus'.tr())),
          DropdownMenuItem(value: 'active', child: Text('activeOnly'.tr())),
          DropdownMenuItem(value: 'inactive', child: Text('inactiveOnly'.tr())),
        ],
        onChanged: (value) {
          if (value != null) {
            setState(() => _filterStatus = value);
          }
        },
      ),
    );
  }

  Widget _buildListView(List<RestaurantEntity> restaurants) {
    return ListView.separated(
      padding: const .all(24),
      itemCount: restaurants.length + 1,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        return index == restaurants.length ? SizedBox(height: 50.0) : RestaurantCard(
          restaurant: restaurants[index],
          onTap: () => _handleRestaurantTap(restaurants[index]),
          onEdit: () => _handleEditRestaurant(restaurants[index]),
          onDelete: () => _handleDeleteRestaurant(restaurants[index]),
        );
      },
    );
  }

  Widget _buildNoResultsFound() {
    return Center(
      child: Column(
        mainAxisAlignment: .center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'noResults'.tr(),
            style: AppTextStyles.heading3(context),
          ),
          const SizedBox(height: 8),
          Text(
            'retryAgain'.tr(),
            style: AppTextStyles.textSecondary(context),
          ),
        ],
      ),
    );
  }

  void _handleAddRestaurant() {
    showDialog(
      context: context,
      builder: (context) => BlocProvider.value( //To use the current bloc instance , not create new one
        value: context.read<RestaurantDetailsBloc>(),
        child: const RestaurantDialog(), // No restaurant parameter = add mode
      ),
    );
  }

  void _handleRestaurantTap(RestaurantEntity restaurant) {
    context.goNamed(
      RouteNames.restaurantDetails,
      pathParameters: {
        'id': restaurant.id.toString(),
      },
    );
  }

  void _handleEditRestaurant(RestaurantEntity restaurant) {
    showDialog(
      context: context,
      builder: (context) => BlocProvider.value(
        value: context.read<RestaurantDetailsBloc>(),
        child: RestaurantDialog(restaurant: restaurant), // With restaurant = edit mode
      ),
    );
  }

  void _handleDeleteRestaurant(RestaurantEntity restaurant) {
    // TODO: Show confirmation dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('deleteRestaurant'.tr()),
        content: Text('${'areYouSure'.tr()} ${restaurant.name_en}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('cancel'.tr()),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Delete restaurant
              Navigator.pop(context);
            },
            style: AppButtonStyles.danger(context),
            child: Text('delete'.tr()),
          ),
        ],
      ),
    );
  }
}*/
