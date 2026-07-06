import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:select_dashboard/core/blocs/drawer_cubit.dart';
import 'package:select_dashboard/core/enums/request_state.dart';
import 'package:select_dashboard/core/general_pages/home_shell.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/error_widget.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';
import 'package:select_dashboard/features/restaurants/presentation/cubits/selected_restaurant_cubit.dart';
import 'package:select_dashboard/features/tables/domain/entities/table_entity.dart';
import 'package:select_dashboard/features/tables/domain/entities/tables_result_entity.dart';
import 'package:select_dashboard/features/tables/presentation/blocs/section/section_bloc.dart';
import 'package:select_dashboard/features/tables/presentation/blocs/table/table_bloc.dart';
import 'package:select_dashboard/features/tables/presentation/widgets/table_dialog.dart';
import 'package:select_dashboard/features/tables/presentation/widgets/tables_app_bar.dart';
import 'package:select_dashboard/features/tables/presentation/widgets/tables_status_filter.dart';
import 'package:select_dashboard/features/tables/presentation/widgets/tables_grid.dart';
import 'package:select_dashboard/features/tables/presentation/widgets/tables_section_switcher.dart';
import 'package:select_dashboard/features/tables/presentation/widgets/table_details_drawer.dart';

class TablesScreen extends StatefulWidget {
  const TablesScreen({super.key});

  @override
  State<TablesScreen> createState() => _TablesScreenState();
}

class _TablesScreenState extends State<TablesScreen> {
  String _selectedView = 'restaurant'.tr();
  int? restaurantId;
  int? _selectedSectionId;
  int? _selectedStatus;
  TableEntity? _selectedTable;
  final bool _isDrawerOpen = false;

  @override
  void initState() {
    super.initState();

    final restaurant = context.read<SelectedRestaurantCubit>().state;

    if (restaurant != null && restaurant.id != null) {
      restaurantId = restaurant.id;

      _fetchTables();

      context.read<SectionsBloc>().add(
        GetSectionsByRestaurantEvent(restaurantId: restaurantId!),
      );
    }
  }

  void _fetchTables() {
    if (restaurantId == null) return;

    context.read<TablesBloc>().add(
      GetTablesByRestaurantEvent(
        restaurantId: restaurantId!,
        sectionId: _selectedSectionId,
        status: _selectedStatus,
        pageNumber: 1,
      ),
    );
  }

  void _loadMoreTables() {
    if (restaurantId == null) return;

    final state = context.read<TablesBloc>().state;

    if (state.requestStatus == RequestStatus.loading ||
        (state.hasReachedMax ?? false)) {
      return;
    }

    context.read<TablesBloc>().add(
      GetTablesByRestaurantEvent(
        restaurantId: restaurantId!,
        sectionId: _selectedSectionId,
        status: _selectedStatus,
        pageNumber: 0,
      ),
    );
  }

  void _openDetailsDrawer(TableEntity table) {
    context.read<DrawerCubit>().openDrawer(table);
    Scaffold.of(context).openEndDrawer();
  }

  void _openAssignTableDrawer(TableEntity table) {
    setState(() {
      showReservationDrawer = true;
    });
    context.read<DrawerCubit>().openDrawer(table);
    Scaffold.of(context).openEndDrawer();
  }

  void _closeDrawer() {
    context.read<DrawerCubit>().closeDrawer();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SelectedRestaurantCubit, RestaurantEntity?>(
      listenWhen: (previous, current) =>
      previous?.id != current?.id && current != null,
      listener: (context, restaurant) {
        if (restaurant == null || restaurant.id == null) return;
        if (restaurantId == restaurant.id) return;

        restaurantId = restaurant.id;
        _selectedSectionId = null;
        _selectedStatus = null;
        _selectedView = 'restaurant'.tr();

        _fetchTables();

        context.read<SectionsBloc>().add(
          GetSectionsByRestaurantEvent(restaurantId: restaurantId!),
        );
      },
      child: BlocListener<TablesBloc, BaseState<TablesResultEntity>>(
        listenWhen: (previous, current) {
          // Only listen when there's a message (indicates reservation was added)
          return current.message != null &&
              current.message!.isNotEmpty &&
              previous.message != current.message;
        },
        listener: (context, state) {
          if (state.isSuccess && state.message != null) {
            // Show success SnackBar
            SnackbarService.showSuccess(context, message: state.message!);
          } else if (state.isError && state.message != null) {
            // Show error SnackBar
            SnackbarService.showError(context, message: state.errorMessage);
          }
        },
        child: Stack(
          children: [
            Scaffold(
              backgroundColor: Colors.grey.withValues(alpha: 0.05),
              appBar: const TablesAppBar(),
              body: _buildBody(),
              floatingActionButton: FloatingActionButton(
                onPressed: _handleAddTable,
                shape: const CircleBorder(),
                child: const Icon(Icons.add),
              ),
            ),

            if (_isDrawerOpen) ...[
              GestureDetector(
                onTap: _closeDrawer,
                child: Container(
                  color: Colors.black.withValues(alpha: 0.5),
                ),
              ),

              Positioned(
                right: 0.0,
                top: 0.0,
                bottom: 0.0,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(1.0, 0.0),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: const AlwaysStoppedAnimation(1),
                    curve: Curves.easeInOut,
                  )),
                  child: _selectedTable != null
                      ? TableDetailsDrawer(
                    table: _selectedTable!,
                    onPrintQR: () {
                      print('Printing QR Functionality');
                    },
                    onAddReservation: () {
                      _closeDrawer();
                      print('Add Reservation Functionality');
                    },
                    onDeleteTable: () async {
                      await _handleDeleteTable(
                        _selectedTable!.id!,
                        _selectedTable!.restaurantId,
                      );
                    },
                    onClose: _closeDrawer,
                  )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<TableEntity> _allTables = [];
  int _totalCount = 0;
  int _availableCount = 0;
  int _occupiedCount = 0;
  int _reservedCount = 0;

  Widget _buildBody() {
    if (restaurantId == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return BlocBuilder<TablesBloc, BaseState<TablesResultEntity>>(
      builder: (context, state) {
        _allTables = state.data?.tables ?? [];

        if (state.data != null && _selectedStatus == null) {
          _totalCount = (state.data!.statusCounts.available + state.data!.statusCounts.equipped + state.data!.statusCounts.reserved);

          _availableCount = _allTables.where((t) => t.status == 1).length;
          _occupiedCount = _allTables.where((t) => t.status == 0).length;
          _reservedCount = _allTables.where((t) => t.status == 2).length;
        }

        final filteredTables = _allTables;

        return Column(
          spacing: 10.0,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TablesSectionSwitcher(
              selectedView: _selectedView,
              onChanged: (view, sectionId) {
                setState(() {
                  _selectedView = view;
                  _selectedSectionId = sectionId;
                  _selectedStatus = null;
                });
                _fetchTables();
              },
            ),
            TablesStatusFilter(
              totalCount: _totalCount,
              availableCount: _availableCount,
              occupiedCount: _occupiedCount,
              reservedCount: _reservedCount,
              selectedStatus: _selectedStatus,
              onStatusChanged: (status) {
                setState(() {
                  _selectedStatus = status;
                });
                _fetchTables();
              },
            ),
            Expanded(
              child: _buildContent(state, filteredTables),
            ),
          ],
        );
      },
    );
  }

  Widget _buildContent(
      BaseState<TablesResultEntity> state, List<TableEntity> tables) {
    if (state.isLoading && tables.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.isError && tables.isEmpty) {
      return GeneralErrorWidget(
        message: state.errorMessage,
        onRetry: _fetchTables,
      );
    }

    return TablesGrid(
      tables: tables,
      onTableTap: _openDetailsDrawer,
      onAssignTable: _openAssignTableDrawer,
      onLoadMore: _loadMoreTables,
      isLoadingMore: state.requestStatus == RequestStatus.loading && tables.isNotEmpty,
      hasReachedMax: state.hasReachedMax ?? false,
    );
  }

  void _handleAddTable() {
    showDialog(
      context: context,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(
            value: context.read<TablesBloc>(),
          ),
          BlocProvider.value(
            value: context.read<SectionsBloc>(),
          ),
        ],
        child: TableDialog(
          restaurantId: restaurantId!,
          currentSectionId: _selectedSectionId,
          currentStatus: _selectedStatus,
        ),
      ),
    );
  }

  Future<void> _handleDeleteTable(int tableId, int restaurantId) async {
   /*final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const ConfirmationDialog(
        title: 'delete',
        message: 'areYouSure',
        confirmText: 'delete',
        icon: Icons.delete_outline,
        confirmColor: Colors.red,
      ),
    );

    if (confirmed != true) return;

    context.read<DrawerCubit>().closeDrawer();
    Navigator.of(context).pop();

    context.read<TablesBloc>().add(
      DeleteTableEvent(
        tableId: tableId,
        restaurantId: restaurantId,
        sectionId: _selectedSectionId,
        status: _selectedStatus,
      ),
    );*/
  }
}