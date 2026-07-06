import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:select_dashboard/core/enums/request_state.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/error_widget.dart';
import 'package:select_dashboard/features/promotions/domain/entities/promotion_entity.dart';
import 'package:select_dashboard/features/promotions/presentation/blocs/promotions_bloc/promotions_bloc.dart';
import 'package:select_dashboard/features/promotions/presentation/widgets/promotions_header.dart';
import 'package:select_dashboard/features/promotions/presentation/widgets/promotions_table.dart';
import 'package:select_dashboard/features/promotions/presentation/widgets/pagination_controls.dart';
import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';
import 'package:select_dashboard/features/restaurants/presentation/cubits/selected_restaurant_cubit.dart';

class PromotionsScreen extends StatefulWidget {
  const PromotionsScreen({super.key});

  @override
  State<PromotionsScreen> createState() => _PromotionsScreenState();
}

class _PromotionsScreenState extends State<PromotionsScreen> {
  int currentPage = 1;
  int? restaurantId;

  // Filter states
  String _searchQuery = '';
  String? _typeFilter;
  String? _statusFilter;

  // Cache all promotions for client-side filtering
  List<PromotionEntity> _allPromotions = [];

  @override
  void initState() {
    super.initState();
    final restaurant = context.read<SelectedRestaurantCubit>().state;
    if (restaurant?.id != null) {
      restaurantId = restaurant!.id;
      _loadPromotions();
    }
  }

  void _loadPromotions() {
    if (restaurantId == null) return;

    context.read<PromotionsBloc>().add(
      GetPromotionsEvent(
        restaurantId: restaurantId!,
        pageNumber: currentPage,
      ),
    );
  }

  void _handleRestaurantChange() {
    setState(() {
      currentPage = 1;
      _searchQuery = '';
      _typeFilter = null;
      _statusFilter = null;
      _allPromotions = [];
    });
    _loadPromotions();
  }

  void _goToPreviousPage() {
    if (currentPage > 1) {
      setState(() {
        currentPage--;
      });
      _loadPromotions();
    }
  }

  void _goToNextPage() {
    final state = context.read<PromotionsBloc>().state;
    if (!state.hasReachedMax!) {
      setState(() {
        currentPage++;
      });
      _loadPromotions();
    }
  }

  List<PromotionEntity> _filterPromotions(List<PromotionEntity> promotions) {
    var filtered = promotions;

    // Search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((promo) {
        final query = _searchQuery.toLowerCase();
        return promo.name_en.toLowerCase().contains(query) ||
            promo.name_ar.toLowerCase().contains(query) ||
            promo.target_name.toLowerCase().contains(query);
      }).toList();
    }

    // Type filter - FIXED LOGIC
    if (_typeFilter != null && _typeFilter!.isNotEmpty) {
      filtered = filtered.where((promo) {
        final isBuyXGetY = promo.min_quantity > 0 && promo.free_quantity > 0;

        if (_typeFilter == 'buyOneGetOne'.tr()) {
          return isBuyXGetY;
        } else if (_typeFilter == 'percentage'.tr()) {
          return !isBuyXGetY && promo.discount_type == 1;
        } else if (_typeFilter == 'fixedLabel'.tr()) {
          return !isBuyXGetY && promo.discount_type == 0;
        }
        return false;
      }).toList();
    }

    // Status filter
    if (_statusFilter != null && _statusFilter!.isNotEmpty) {
      filtered = filtered.where((promo) {
        final isExpired = _isPromotionExpired(promo);

        if (_statusFilter == 'active'.tr()) {
          return promo.isActive && !isExpired;
        } else if (_statusFilter == 'scheduled'.tr()) {
          return !promo.isActive && !isExpired;
        } else if (_statusFilter == 'expired'.tr()) {
          return isExpired;
        }
        return false;
      }).toList();
    }

    return filtered;
  }

  bool _isPromotionExpired(PromotionEntity promo) {
    try {
      final until = DateTime.parse(promo.available_until);
      return DateTime.now().isAfter(until) && until.year <= 2100;
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SelectedRestaurantCubit, RestaurantEntity?>(
      listenWhen: (previous, current) =>
      previous?.id != current?.id && current != null,
      listener: (context, restaurant) {
        if (restaurant?.id == null || restaurantId == restaurant!.id) return;
        restaurantId = restaurant.id;
        _handleRestaurantChange();
      },
      child: Scaffold(
        body: restaurantId == null
            ? const Center(child: CircularProgressIndicator())
            : BlocBuilder<PromotionsBloc, BaseState<dynamic>>(
          builder: (context, state) {
            // Update cached promotions when data arrives
            if (state.data != null && state.data is List<PromotionEntity>) {
              _allPromotions = state.data as List<PromotionEntity>;
            }

            return Padding(
              padding: const .all(24.0),
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  PromotionsHeader(
                    totalCount: _allPromotions.length,
                    onSearchChanged: (query) {
                      setState(() {
                        _searchQuery = query;
                      });
                    },
                    onTypeFilterChanged: (type) {
                      setState(() {
                        _typeFilter = type;
                      });
                    },
                    onStatusFilterChanged: (status) {
                      setState(() {
                        _statusFilter = status;
                      });
                    },
                    restaurantId: restaurantId!,
                  ),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: .only(
                          bottomLeft: .circular(12.0),
                          bottomRight: .circular(12.0),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10.0,
                            offset: const Offset(0.0, 2.0),
                          ),
                        ],
                      ),
                      child: Builder(
                        builder: (context) {
                          if (state.requestStatus == RequestStatus.loading && currentPage == 1) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                          if (state.requestStatus == RequestStatus.error) {
                            return GeneralErrorWidget(
                              message: state.message ?? 'error'.tr(),
                              onRetry: _loadPromotions,
                            );
                          }

                          if (state.data == null || state.data!.isEmpty) {
                            return Center(
                              child: Text(
                                'noCampaignsFound'.tr(),
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            );
                          }

                          // Apply filters
                          final filteredPromotions = _filterPromotions(_allPromotions);

                          if (filteredPromotions.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisAlignment: .center,
                                children: [
                                  const Icon(
                                    Icons.search_off,
                                    size: 48.0,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(height: 16.0),
                                  Text(
                                    'noCampaignsMatchFilters'.tr(),
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            );
                          }

                          final totalPromotions = filteredPromotions.length;

                          return Column(
                            children: [
                              Expanded(
                                child: PromotionsTable(
                                  promotions: filteredPromotions,
                                  isLoading: state.requestStatus == RequestStatus.loading,
                                  restaurantId: restaurantId!,
                                ),
                              ),
                              PaginationControls(
                                currentPage: currentPage,
                                totalItems: totalPromotions,
                                hasReachedMax: state.hasReachedMax!,
                                onPrevious: _goToPreviousPage,
                                onNext: _goToNextPage,
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}