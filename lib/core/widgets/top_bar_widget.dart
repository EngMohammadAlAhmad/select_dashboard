import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:select_dashboard/core/routes/route_paths.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/utils/responsive_utils.dart';
import 'package:select_dashboard/core/widgets/live_date_time_widget.dart';
import 'package:select_dashboard/features/auth/domain/entities/login_entity.dart';
import 'package:select_dashboard/features/auth/presentation/blocs/auth/auth_bloc.dart';
import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';
import 'package:select_dashboard/features/restaurants/presentation/blocs/restaurant/restaurant_bloc.dart';
import 'package:select_dashboard/features/restaurants/presentation/blocs/restaurant_details/restaurant_details_bloc.dart';
import 'package:select_dashboard/features/restaurants/presentation/cubits/selected_restaurant_cubit.dart';
import 'package:select_dashboard/features/restaurants/presentation/widgets/restaurant_dialog.dart';

class TopBarWidget extends StatefulWidget {
  final Widget child;
  const TopBarWidget({super.key, required this.child});

  @override
  State<TopBarWidget> createState() => _TopBarWidgetState();
}

class _TopBarWidgetState extends State<TopBarWidget> {
  @override
  void initState() {
    super.initState();
    context.read<RestaurantBloc>().add(GetAllRestaurantsEvent());
  }

  void _showAddRestaurantDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: context.read<RestaurantDetailsBloc>()),
          BlocProvider.value(value: context.read<RestaurantBloc>()),
        ],
        child: RestaurantDialog(parentContext: context),
      ),
    );
  }

  void _showEditRestaurantDialog(RestaurantEntity restaurant) {
    showDialog(
      context: context,
      builder: (dialogContext) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: context.read<RestaurantDetailsBloc>()),
          BlocProvider.value(value: context.read<RestaurantBloc>()),
        ],
        child: RestaurantDialog(restaurant: restaurant, parentContext: context),
      ),
    );
  }

  /*void _deleteRestaurant(RestaurantEntity restaurant) {}*/

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, BaseState<LoginEntity>>(
      listener: (context, state) {
        if (state.isSuccess) {
          context.go(RoutePaths.login);
        }
      },
      child: Column(
        children: [
          _buildTopBar(context),
          Expanded(child: widget.child),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, screenSize) {
        if (screenSize == .mobile) {
          return _buildMobileTopBar(context);
        } else if (screenSize == .tablet) {
          return _buildTabletTopBar(context);
        } else {
          return _buildDesktopTopBar(context);
        }
      },
    );
  }

  Widget _buildDesktopTopBar(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        margin: const .fromLTRB(5.0, 10.0, 10.0, 10.0),
        height: 60.0,
        padding: const .symmetric(horizontal: 10.0),
        decoration: BoxDecoration(
          borderRadius: AppRadius.large,
          color: Theme.of(context).colorScheme.surface,
          boxShadow: const [
            BoxShadow(
              blurRadius: 5.0,
              offset: Offset(0.0, 2.0),
              color: Colors.black12,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: .spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  SvgPicture.asset('assets/icons/branch_icon.svg'),
                  const SizedBox(width: 5.0),
                  BlocBuilder<RestaurantBloc, BaseState<List<RestaurantEntity>>>(
                    builder: (context, state) {
                      if (state.isLoading) {
                        return const CircularProgressIndicator();
                      }
                      if (state.isSuccess && state.data!.isNotEmpty) {
                        final restaurants = state.data!;
                        return BlocBuilder<SelectedRestaurantCubit, RestaurantEntity?>(
                          builder: (context, selectedRestaurant) {
                            final current = selectedRestaurant ?? restaurants.first;
                            if (selectedRestaurant == null) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                context.read<SelectedRestaurantCubit>().setRestaurant(current);
                              });
                            }
                            return Column(
                              crossAxisAlignment: .start,
                              mainAxisAlignment: .center,
                              children: [
                                Text(
                                  current.branchCode,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                SizedBox(
                                  width: 130.0,
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<RestaurantEntity>(
                                      value: current,
                                      items: restaurants.map((restaurant) {
                                        return DropdownMenuItem(
                                          value: restaurant,
                                          child: _buildRestaurantDropdownItem(
                                            context,
                                            restaurant,
                                            isSelected: restaurant.id == current.id,
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: (value) {
                                        if (value != null) {
                                          context.read<SelectedRestaurantCubit>().setRestaurant(value);
                                        }
                                      },
                                      isDense: true,
                                      icon: const Icon(Icons.keyboard_arrow_down_outlined),
                                      selectedItemBuilder: (context) {
                                        return restaurants.map((restaurant) {
                                          return Text(
                                            restaurant.name_en,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium!
                                                .copyWith(fontWeight: .bold),
                                          );
                                        }).toList();
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                  const SizedBox(width: 8.0),
                  IconButton(
                    onPressed: _showAddRestaurantDialog,
                    icon: const Icon(Icons.add_circle_outline),
                    tooltip: 'Add Restaurant',
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.notifications_none),
            ),
            const VerticalDivider(indent: 20.0, endIndent: 20.0, width: 25.0),
            const LiveDateTimeWidget(),
          ],
        ),
      ),
    );
  }

  Widget _buildRestaurantDropdownItem(
      BuildContext context,
      RestaurantEntity restaurant, {
        required bool isSelected,
      }) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 280, maxWidth: 400),
      child: Row(
        mainAxisSize: .min,
        mainAxisAlignment: .spaceBetween,
        children: [
          Flexible(
            child: Text(
              restaurant.name_en,
              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                fontWeight: isSelected ? .bold : .normal,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          InkWell(
            onTap: () {
              Navigator.of(context).pop();
              _showEditRestaurantDialog(restaurant);
            },
            borderRadius: AppRadius.mini,
            child: SvgPicture.asset('assets/icons/edit_button.svg'),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileTopBar(BuildContext context) => const SizedBox.shrink();
  Widget _buildTabletTopBar(BuildContext context) => const SizedBox.shrink();

}