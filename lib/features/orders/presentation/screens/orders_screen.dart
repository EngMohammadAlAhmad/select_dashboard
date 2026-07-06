import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:select_dashboard/core/enums/request_state.dart';
import 'package:select_dashboard/core/params/orders/get_orders_params.dart';
import 'package:select_dashboard/core/params/orders/update_order_status_params.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/features/orders/domain/entities/order_entity.dart';
import 'package:select_dashboard/features/orders/presentation/blocs/order/order_bloc.dart';
import 'package:select_dashboard/features/orders/presentation/widgets/no_orders_widget.dart';
import 'package:select_dashboard/features/orders/presentation/widgets/order_card_widget.dart';
import 'package:select_dashboard/features/orders/presentation/widgets/order_list_card_widget.dart';
import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';
import 'package:select_dashboard/features/restaurants/presentation/cubits/selected_restaurant_cubit.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isBoardView = true; // Only for Live Orders tab
  int? restaurantId;
  String sortDirection = 'desc';
  String _selectedStatusFilter = 'all'; // For All Orders tab filters (all, submitted, preparing, ready, completed, cancelled)
  String _liveOrdersFilter = 'all'; // For Live Orders list view filters

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() {}); // Rebuild to update badge styles
      }
    });
    final restaurant = context.read<SelectedRestaurantCubit>().state;
    if (restaurant?.id != null) {
      restaurantId = restaurant!.id;
      _loadOrdersForAllStatuses();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadOrdersForAllStatuses() {
    if (restaurantId == null) return;
    context.read<OrderBloc>().add(
      GetAllOrdersEvent(
        params: GetAllOrdersParams(
          restaurantId: restaurantId!,
          sortDirection: sortDirection,
        ),
      ),
    );
  }

  void _handleRestaurantChange() {
    setState(() {
      _selectedStatusFilter = 'all';
      _liveOrdersFilter = 'all';
    });
    _loadOrdersForAllStatuses();
  }

  void _handleOrderStatusUpdate(OrderEntity order, String newStatus) {
    if (restaurantId == null) return;

    context.read<OrderBloc>().add(
      UpdateOrderStatusEvent(
        params: UpdateOrderStatusParams(
          orderId: order.id,
          restaurantId: restaurantId!,
          sortDirection: sortDirection,
          newStatus: newStatus,
        ),
      ),
    );
  }

  List<OrderEntity> _getLiveOrders(List<OrderEntity> orders) {
    // Live orders are: submitted, preparing, ready
    return orders.where((order) =>
    order.status == 'submitted' ||
        order.status == 'preparing' ||
        order.status == 'ready'
    ).toList();
  }

  List<OrderEntity> _getFilteredLiveOrders(List<OrderEntity> orders) {
    final liveOrders = _getLiveOrders(orders);
    if (_liveOrdersFilter == 'all') {
      return liveOrders;
    }
    return liveOrders.where((order) => order.status == _liveOrdersFilter).toList();
  }

  List<OrderEntity> _getFilteredAllOrders(List<OrderEntity> orders) {
    if (_selectedStatusFilter == 'all') {
      return orders;
    }
    return orders.where((order) => order.status == _selectedStatusFilter).toList();
  }

  int _getOrderCountByStatus(List<OrderEntity> orders, String status, {bool isLiveOrders = false}) {
    if (isLiveOrders) {
      final liveOrders = _getLiveOrders(orders);
      if (status == 'all') return liveOrders.length;
      return liveOrders.where((order) => order.status == status).length;
    } else {
      if (status == 'all') return orders.length;
      return orders.where((order) => order.status == status).length;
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
        backgroundColor: Colors.transparent,
        body: Column(
          crossAxisAlignment: .start,
          children: [
            _buildHeader(),
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildLiveOrdersTab(),
                  _buildAllOrdersTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const .only(left: 10.0, right: 10.0),
      child: Text(
        'orders'.tr(),
        style: Theme.of(context).textTheme.displayLarge!.copyWith(
          color: AppColors.secondary,
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return BlocBuilder<OrderBloc, BaseState<List<OrderEntity>>>(
      builder: (context, state) {
        final allOrders = state.data ?? [];
        final liveOrdersCount = _getLiveOrders(allOrders).length;
        final allOrdersCount = allOrders.length;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
          //padding: const EdgeInsets.all(5.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: AppRadius.ordinary,
            boxShadow: [
              BoxShadow(
                blurRadius: 8.0,
                color: Colors.black.withValues(alpha: 0.06),
                offset: const Offset(0.0, 2.0),
              ),
            ],
          ),
          child: TabBar(
            controller: _tabController,
            indicator: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.secondary,
                  AppColors.primary.withValues(alpha: 0.8),
                ],
                begin: .topLeft,
                end: .bottomRight,
              ),
              borderRadius: AppRadius.small,
              boxShadow: [
                BoxShadow(
                  blurRadius: 8.0,
                  spreadRadius: 0.0,
                  color: AppColors.primary.withValues(alpha: 0.25),
                  offset: const Offset(0.0, 3.0),
                ),
              ],
            ),
            indicatorSize: .tab,
            dividerColor: Colors.transparent,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.grey.shade600,
            labelStyle: Theme.of(context).textTheme.titleMedium!.copyWith(
              fontWeight: .bold,
              letterSpacing: 0.2,
            ),
            unselectedLabelStyle: Theme.of(context).textTheme.titleMedium!.copyWith(
              fontWeight: .w500,
              letterSpacing: 0.1,
            ),
            tabs: [
              Tab(
                height: 35.0,
                child: Row(
                  mainAxisAlignment: .center,
                  children: [
                    Icon(
                      Icons.wifi_tethering_rounded,
                      size: 20.0,
                    ),
                    const SizedBox(width: 8.0),
                    Text('liveOrders'.tr()),
                    if (liveOrdersCount > 0) ...[
                      const SizedBox(width: 8.0),
                      Container(
                        padding: const .symmetric(
                          horizontal: 8.0,
                          vertical: 2.0,
                        ),
                        decoration: BoxDecoration(
                          color: _tabController.index == 0
                              ? Colors.white.withValues(alpha: 0.25)
                              : AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: AppRadius.medium,
                          border: .all(
                            color: _tabController.index == 0
                                ? Colors.white.withValues(alpha: 0.3)
                                : AppColors.primary.withValues(alpha: 0.2),
                            width: 1.0,
                          ),
                        ),
                        child: Text(
                          liveOrdersCount.toString(),
                          style: Theme.of(context).textTheme.bodySmall!.copyWith(
                            color: _tabController.index == 0
                                ? Colors.white
                                : AppColors.primary,
                            fontWeight: .bold,
                            fontSize: 11.0,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Tab(
                height: 35.0,
                child: Row(
                  mainAxisAlignment: .center,
                  children: [
                    Icon(
                      Icons.inventory_2_rounded,
                      size: 20.0,
                    ),
                    const SizedBox(width: 8.0),
                    Text('allOrders'.tr()),
                    if (allOrdersCount > 0) ...[
                      const SizedBox(width: 8.0),
                      Container(
                        padding: const .symmetric(
                          horizontal: 8.0,
                          vertical: 2.0,
                        ),
                        decoration: BoxDecoration(
                          color: _tabController.index == 1
                              ? Colors.white.withValues(alpha: 0.25)
                              : Colors.grey.shade200,
                          borderRadius: AppRadius.medium,
                          border: Border.all(
                            color: _tabController.index == 1
                                ? Colors.white.withValues(alpha: 0.3)
                                : Colors.grey.shade300,
                            width: 1.0,
                          ),
                        ),
                        child: Text(
                          allOrdersCount.toString(),
                          style: Theme.of(context).textTheme.bodySmall!.copyWith(
                            color: _tabController.index == 1
                                ? Colors.white
                                : Colors.grey.shade700,
                            fontWeight: .bold,
                            fontSize: 11.0,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==================== LIVE ORDERS TAB ====================
  Widget _buildLiveOrdersTab() {
    return Column(
      crossAxisAlignment: .start,
      children: [
        //const SizedBox(height: 10.0),
        _buildLiveOrdersHeader(),
        if (!_isBoardView) _buildLiveOrdersFilterTabs(),
        Expanded(
          child: _isBoardView ? _buildBoardView() : _buildLiveOrdersListView(),
        ),
      ],
    );
  }

  Widget _buildLiveOrdersHeader() {
    return Container(
      padding: const .fromLTRB(10.0, 0.0, 10.0, 5.0),
      child: Row(
        mainAxisAlignment: .end,
        children: [
          _buildViewButton(
            icon: 'list_icon.svg',
            label: 'list'.tr(),
            isSelected: !_isBoardView,
            onTap: () => setState(() => _isBoardView = false),
          ),
          _buildViewButton(
            icon: 'board_icon.svg',
            label: 'board'.tr(),
            isSelected: _isBoardView,
            onTap: () => setState(() => _isBoardView = true),
          ),
        ],
      ),
    );
  }

  Widget _buildViewButton({
    required String icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isRTL = Directionality.of(context) == .rtl;

    final isList = label == 'list'.tr();
    final isBoard = label == 'board'.tr();

    BorderRadius borderRadius = .only(
      topLeft: .circular(
        (!isRTL && isList) || (isRTL && isBoard) ? 10.0 : 0.0,
      ),
      bottomLeft: .circular(
        (!isRTL && isList) || (isRTL && isBoard) ? 10.0 : 0.0,
      ),
      topRight: .circular(
        (!isRTL && isBoard) || (isRTL && isList) ? 10.0 : 0.0,
      ),
      bottomRight: .circular(
        (!isRTL && isBoard) || (isRTL && isList) ? 10.0 : 0.0,
      ),
    );

    return InkWell(
      onTap: onTap,
      borderRadius: borderRadius,
      child: Container(
        padding: const .symmetric(horizontal: 13.0, vertical: 7.0),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.secondary : Colors.white,
          borderRadius: borderRadius,
          boxShadow: [
            BoxShadow(
              blurRadius: 5.0,
              color: Colors.grey.shade300,
              offset: Offset(isRTL ? -3.0 : 3.0, 1.0),
            )
          ],
        ),
        child: Row(
          children: [
            SvgPicture.asset(
              'assets/icons/$icon',
              colorFilter: .mode(
                isSelected ? Colors.white : Colors.grey,
                .srcIn,
              ),
            ),
            const SizedBox(width: 5.0),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: isSelected ? Colors.white : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveOrdersFilterTabs() {
    return BlocBuilder<OrderBloc, BaseState<List<OrderEntity>>>(
      builder: (context, state) {
        final orders = state.data ?? [];

        return Container(
          padding: const .fromLTRB(10.0, 0.0, 10.0, 10.0),
          child: SingleChildScrollView(
            scrollDirection: .horizontal,
            child: Row(
              spacing: 12.0,
              children: [
                _buildFilterTab(
                  label: 'allOrders'.tr(),
                  status: 'all',
                  count: _getOrderCountByStatus(orders, 'all', isLiveOrders: true),
                  isSelected: _liveOrdersFilter == 'all',
                  onTap: () => setState(() => _liveOrdersFilter = 'all'),
                ),
                _buildFilterTab(
                  label: 'sent'.tr(),
                  status: 'submitted',
                  count: _getOrderCountByStatus(orders, 'submitted', isLiveOrders: true),
                  isSelected: _liveOrdersFilter == 'submitted',
                  color: AppColors.secondary,
                  onTap: () => setState(() => _liveOrdersFilter = 'submitted'),
                ),
                _buildFilterTab(
                  label: 'preparing'.tr(),
                  status: 'preparing',
                  count: _getOrderCountByStatus(orders, 'preparing', isLiveOrders: true),
                  isSelected: _liveOrdersFilter == 'preparing',
                  color: AppColors.primary,
                  onTap: () => setState(() => _liveOrdersFilter = 'preparing'),
                ),
                _buildFilterTab(
                  label: 'ready'.tr(),
                  status: 'ready',
                  count: _getOrderCountByStatus(orders, 'ready', isLiveOrders: true),
                  isSelected: _liveOrdersFilter == 'ready',
                  color: Colors.green,
                  onTap: () => setState(() => _liveOrdersFilter = 'ready'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterTab({
    required String label,
    required String status,
    required int count,
    required bool isSelected,
    required VoidCallback onTap,
    Color? color,
  }) {
    final isRTL = Directionality.of(context) == .rtl;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.mini,
      child: Container(
        padding: const .symmetric(horizontal: 16.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: isSelected ? (color ?? AppColors.secondary) : Colors.white,
          borderRadius: AppRadius.ordinary,
          boxShadow: [
            BoxShadow(
              blurRadius: 3.0,
              color: Colors.grey.shade300,
              offset: const Offset(1.0, 0.0),
            )
          ],
        ),
        child: Row(
          children: [
            if (color != null && status != 'all')
              Container(
                margin: .only(right: isRTL ? 0.0 : 7.0, left: isRTL ? 7.0 : 0.0),
                width: 8.0,
                height: 8.0,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : color,
                  shape: .circle,
                ),
              ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: isSelected ? Colors.white : Colors.grey.shade700,
                fontWeight: .normal,
              ),
            ),
            const SizedBox(width: 8.0),
            Container(
              padding: const .symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.3)
                    : Colors.grey.shade200,
                borderRadius: AppRadius.medium,
              ),
              child: Text(
                count.toString(),
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: isSelected ? Colors.white : Colors.grey.shade700,
                  fontWeight: .normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBoardView() {
    return BlocBuilder<OrderBloc, BaseState<List<OrderEntity>>>(
      builder: (context, state) {
        if (state.requestStatus == RequestStatus.loading && state.data == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.requestStatus == RequestStatus.error) {
          return NoOrdersWidget(
            selectedStatusFilter: _liveOrdersFilter,
            message: state.message ?? 'error'.tr(),
          );
        }

        final allOrders = state.data ?? [];
        final liveOrders = _getLiveOrders(allOrders);

        final submittedOrders =
        liveOrders.where((order) => order.status == 'submitted').toList();
        final preparingOrders =
        liveOrders.where((order) => order.status == 'preparing').toList();
        final readyOrders =
        liveOrders.where((order) => order.status == 'ready').toList();

        return Padding(
          padding: const .symmetric(horizontal: 10.0),
          child: Row(
            spacing: 15.0,
            crossAxisAlignment: .start,
            children: [
              Expanded(
                child: _buildStatusColumn(
                  title: 'sent'.tr(),
                  color: AppColors.secondary,
                  count: submittedOrders.length,
                  orders: submittedOrders,
                ),
              ),
              Expanded(
                child: _buildStatusColumn(
                  title: 'preparing'.tr(),
                  color: AppColors.primary,
                  count: preparingOrders.length,
                  orders: preparingOrders,
                ),
              ),
              Expanded(
                child: _buildStatusColumn(
                  title: 'ready'.tr(),
                  color: Colors.green,
                  count: readyOrders.length,
                  orders: readyOrders,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusColumn({
    required String title,
    required Color color,
    required int count,
    required List<OrderEntity> orders,
  }) {
    final isRTL = Directionality.of(context) == .rtl;
    return Container(
      padding: const .all(10.0),
      decoration: BoxDecoration(
        borderRadius: AppRadius.overMedium,
        color: AppColors.cardBackgroundLight,
      ),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Container(
                margin: .only(right: isRTL ? 0.0 : 7.0, left: isRTL ? 7.0 : 0.0),
                width: 10.0,
                height: 10.0,
                decoration: BoxDecoration(
                  color: color,
                  shape: .circle,
                ),
              ),
              Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const Spacer(),
              Container(
                padding: const .symmetric(horizontal: 8.0, vertical: 2.0),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: AppRadius.medium,
                ),
                child: Text(
                  count.toString(),
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Colors.grey.shade700,
                    fontWeight: .normal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10.0),
          Expanded(
            child: ListView.separated(
              itemCount: orders.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12.0),
              itemBuilder: (context, index) {
                return OrderCardWidget(
                  order: orders[index],
                  statusColor: color,
                  onStatusUpdate: _handleOrderStatusUpdate,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveOrdersListView() {
    return BlocBuilder<OrderBloc, BaseState<List<OrderEntity>>>(
      builder: (context, state) {
        if (state.requestStatus == RequestStatus.loading && state.data == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.requestStatus == RequestStatus.error) {
          return NoOrdersWidget(
            selectedStatusFilter: _liveOrdersFilter,
            message: state.message ?? 'error'.tr(),
          );
        }

        final allOrders = state.data ?? [];
        final filteredOrders = _getFilteredLiveOrders(allOrders);

        if (filteredOrders.isEmpty) {
          return NoOrdersWidget(
            selectedStatusFilter: _liveOrdersFilter,
            message: state.errorMessage,
          );
        }

        return Column(
          children: [
            _buildListHeader(),
            Expanded(
              child: ListView.builder(
                padding: const .symmetric(horizontal: 10.0),
                itemCount: filteredOrders.length,
                itemBuilder: (context, index) {
                  return OrderListCardWidget(
                    order: filteredOrders[index],
                    onStatusUpdate: _handleOrderStatusUpdate,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  // ==================== ALL ORDERS TAB ====================
  Widget _buildAllOrdersTab() {
    return Column(
      crossAxisAlignment: .start,
      children: [
        const SizedBox(height: 10.0),
        _buildAllOrdersFilterTabs(),
        Expanded(
          child: _buildAllOrdersListView(),
        ),
      ],
    );
  }

  Widget _buildAllOrdersFilterTabs() {
    return BlocBuilder<OrderBloc, BaseState<List<OrderEntity>>>(
      builder: (context, state) {
        final orders = state.data ?? [];

        return Container(
          padding: const .symmetric(horizontal: 10.0, vertical: 12.0),
          child: SingleChildScrollView(
            scrollDirection: .horizontal,
            child: Row(
              spacing: 12.0,
              children: [
                _buildFilterTab(
                  label: 'allOrders'.tr(),
                  status: 'all',
                  count: _getOrderCountByStatus(orders, 'all'),
                  isSelected: _selectedStatusFilter == 'all',
                  onTap: () => setState(() => _selectedStatusFilter = 'all'),
                ),
                _buildFilterTab(
                  label: 'sent'.tr(),
                  status: 'submitted',
                  count: _getOrderCountByStatus(orders, 'submitted'),
                  isSelected: _selectedStatusFilter == 'submitted',
                  color: AppColors.secondary,
                  onTap: () => setState(() => _selectedStatusFilter = 'submitted'),
                ),
                _buildFilterTab(
                  label: 'preparing'.tr(),
                  status: 'preparing',
                  count: _getOrderCountByStatus(orders, 'preparing'),
                  isSelected: _selectedStatusFilter == 'preparing',
                  color: AppColors.primary,
                  onTap: () => setState(() => _selectedStatusFilter = 'preparing'),
                ),
                _buildFilterTab(
                  label: 'ready'.tr(),
                  status: 'ready',
                  count: _getOrderCountByStatus(orders, 'ready'),
                  isSelected: _selectedStatusFilter == 'ready',
                  color: Colors.green,
                  onTap: () => setState(() => _selectedStatusFilter = 'ready'),
                ),
                _buildFilterTab(
                  label: 'completed'.tr(),
                  status: 'completed',
                  count: _getOrderCountByStatus(orders, 'completed'),
                  isSelected: _selectedStatusFilter == 'completed',
                  color: Colors.blue,
                  onTap: () => setState(() => _selectedStatusFilter = 'completed'),
                ),
                _buildFilterTab(
                  label: 'cancelled'.tr(),
                  status: 'cancelled',
                  count: _getOrderCountByStatus(orders, 'cancelled'),
                  isSelected: _selectedStatusFilter == 'cancelled',
                  color: Colors.red,
                  onTap: () => setState(() => _selectedStatusFilter = 'cancelled'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAllOrdersListView() {
    return BlocBuilder<OrderBloc, BaseState<List<OrderEntity>>>(
      builder: (context, state) {
        if (state.requestStatus == RequestStatus.loading && state.data == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.requestStatus == RequestStatus.error) {
          return NoOrdersWidget(
            selectedStatusFilter: _selectedStatusFilter,
            message: state.message ?? 'error'.tr(),
          );
        }

        final allOrders = state.data ?? [];
        final filteredOrders = _getFilteredAllOrders(allOrders);

        if (filteredOrders.isEmpty) {
          return NoOrdersWidget(
            selectedStatusFilter: _selectedStatusFilter,
            message: state.errorMessage,
          );
        }

        return Column(
          children: [
            _buildListHeader(),
            Expanded(
              child: ListView.builder(
                padding: const .symmetric(horizontal: 10.0),
                itemCount: filteredOrders.length,
                itemBuilder: (context, index) {
                  return OrderListCardWidget(
                    order: filteredOrders[index],
                    onStatusUpdate: _handleOrderStatusUpdate,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildListHeader() {
    return Padding(
      padding: const .symmetric(horizontal: 20.0, vertical: 0.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              'tableCapital'.tr(),
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'statusCapital'.tr(),
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              'itemsCapital'.tr(),
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'totalCapital'.tr(),
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'actionCapital'.tr(),
              textAlign: .right,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}