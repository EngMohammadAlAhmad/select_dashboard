import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/error_widget.dart';
import 'package:select_dashboard/features/restaurants/presentation/blocs/restaurant_details/restaurant_details_bloc.dart';
import 'package:select_dashboard/features/restaurants/presentation/widgets/restaurant_dialog.dart';
import 'package:select_dashboard/features/restaurants/presentation/widgets/restaurant_details_content_widget.dart';
import 'package:select_dashboard/features/tables/domain/entities/tables_result_entity.dart';
import 'package:select_dashboard/features/tables/presentation/blocs/table/table_bloc.dart';
import 'package:select_dashboard/features/tables/presentation/widgets/table_dialog.dart';
import 'package:select_dashboard/features/restaurants/presentation/widgets/restaurant_header_widget.dart';
import 'package:select_dashboard/features/restaurants/presentation/widgets/view_switcher_widget.dart';

class RestaurantDetailsScreen extends StatefulWidget {
  final String restaurantId;

  const RestaurantDetailsScreen({
    super.key,
    required this.restaurantId,
  });

  @override
  State<RestaurantDetailsScreen> createState() => _RestaurantDetailsScreenState();
}

class _RestaurantDetailsScreenState extends State<RestaurantDetailsScreen> {
  late ScrollController _scrollController;
  String _selectedView = 'tables'.tr();

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    context.read<RestaurantDetailsBloc>().add(
      GetRestaurantByIdEvent(restaurantId: int.parse(widget.restaurantId)),
    );

    /*context.read<TablesBloc>().add(
      GetTablesByRestaurantEvent(restaurantId: int.parse(widget.restaurantId)),
    );*/

  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      //body: BlocListener<TablesBloc, BaseState<List<TableEntity>>>(
      body: BlocListener<TablesBloc, BaseState<TablesResultEntity>>(
        listener: (context, state) {
          /*if (state.isSuccess && state.data![0].id == 0) {

          }*/
        },
        child: BlocBuilder<RestaurantDetailsBloc, BaseState<dynamic>>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state.isError) {
              return GeneralErrorWidget(
                message: state.errorMessage,
                onRetry: () {
                  context.read<RestaurantDetailsBloc>().add(
                    GetRestaurantByIdEvent(
                      restaurantId: int.parse(widget.restaurantId),
                    ),
                  );
                },
              );
            } else if (state.data != null) {
              final restaurant = state.data!;
              return CustomScrollView(
                controller: _scrollController,
                slivers: [
                  _buildAppBar(context),
                  SliverToBoxAdapter(
                    child: RestaurantHeaderWidget(restaurant: restaurant),
                  ),
                  SliverToBoxAdapter(
                    child: ViewSwitcherWidget(
                      selectedView: _selectedView,
                      onViewChanged: (view) =>
                          setState(() => _selectedView = view),
                      isDark: isDark,
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 16.0)),
                  if (_selectedView == 'details'.tr())
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const .symmetric(horizontal: 16.0),
                        child: RestaurantDetailsContent(
                          restaurant: restaurant,
                          isDark: isDark,
                          onOpenUrl: _launchUrl,
                          onCallPhone: _launchPhone,
                          onSendEmail: _launchEmail,
                        ),
                      ),
                    )
                ],
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
      floatingActionButton: _selectedView == 'tables'.tr()
          ? FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: Text('addTable'.tr()),
        onPressed: _handleAddTable,
      ) : null,
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      floating: true,
      snap: true,
      elevation: 0,
      backgroundColor: Theme.of(context).colorScheme.surface,
      title: Text('restaurantDetails'.tr()),
      actions: [
        if (_selectedView == 'details'.tr())
          BlocBuilder<RestaurantDetailsBloc, BaseState<dynamic>>(
            builder: (context, state) {
              if (state.data != null) {
                return IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'editRestaurant'.tr(),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) =>
                          BlocProvider.value(
                            value: context.read<RestaurantDetailsBloc>(),
                            child: RestaurantDialog(restaurant: state.data!),
                          ),
                    );
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
        const SizedBox(width: 8.0),
      ],
    );
  }

  void _handleAddTable() {
    showDialog(
      context: context,
      builder: (context) =>
          BlocProvider.value(
            value: context.read<TablesBloc>(),
            child: TableDialog(restaurantId: int.parse(widget.restaurantId)),
          ),
    );
  }


  void _launchUrl(String url) async {}

  void _launchPhone(String phone) async {}

  void _launchEmail(String email) async {}
}