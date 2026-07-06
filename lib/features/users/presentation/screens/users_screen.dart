import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:select_dashboard/core/enums/request_state.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';
import 'package:select_dashboard/features/restaurants/presentation/cubits/selected_restaurant_cubit.dart';
import 'package:select_dashboard/features/users/domain/entities/user_entity.dart';
import 'package:select_dashboard/features/users/presentation/blocs/user_management/user_management_bloc.dart';
import 'package:select_dashboard/features/users/presentation/widgets/user_card.dart';
import 'package:select_dashboard/features/users/presentation/widgets/users_empty_state.dart';
import 'package:select_dashboard/features/users/presentation/widgets/users_header.dart';
import 'package:select_dashboard/features/users/presentation/widgets/users_loading_shimmer.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  int? restaurantId;

  @override
  void initState() {
    super.initState();
    final restaurant = context.read<SelectedRestaurantCubit>().state;
    if (restaurant?.id != null) {
      restaurantId = restaurant!.id;
      _loadUsers();
    }
  }

  void _loadUsers() {
    if (restaurantId != null) {
      context.read<UserManagementBloc>().add(GetAllUsersEvent(restaurantId: restaurantId!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SelectedRestaurantCubit, RestaurantEntity?>(
      listenWhen: (previous, current) =>
      previous?.id != current?.id && current != null,
      listener: (context, restaurant) {
        if (restaurant?.id == null || restaurantId == restaurant!.id) return;
        // Wrap state change in setState() to trigger rebuild
        setState(() {
          restaurantId = restaurant.id;
        });
        _loadUsers();
      },
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        body: restaurantId == null
            ? const Center(child: CircularProgressIndicator())
            : Padding(
          padding: const .all(24.0),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              UsersHeader(
                restaurantId: restaurantId!,
              ),
              const SizedBox(height: 24.0),
              Expanded(
                child: BlocBuilder<UserManagementBloc, BaseState<dynamic>>(
                  builder: (context, state) {
                    switch (state.requestStatus) {
                      case RequestStatus.loading:
                        return const UsersLoadingShimmer();

                      case RequestStatus.success:
                        final users = state.data as List<UserEntity>? ?? [];
                        if (users.isEmpty) return UsersEmptyState(restaurantId: restaurantId!);

                        return RefreshIndicator(
                          onRefresh: () async => _loadUsers(),
                          child: GridView.builder(
                            padding: EdgeInsets.zero,
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: _getCrossAxisCount(context),
                              childAspectRatio: _getChildAspectRatio(context),
                              crossAxisSpacing: 5.0,
                              mainAxisSpacing: 5.0,
                            ),
                            itemCount: users.length,
                            itemBuilder: (context, index) => UserCard(user: users[index]),
                          ),
                        );

                      case RequestStatus.error:
                        return _buildErrorState(state.message ?? 'error'.tr());

                      default:
                        return const SizedBox.shrink();
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _getChildAspectRatio(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1400) return 1.3;
    if (width > 1000) return 1.4;
    if (width > 600) return 1.5;
    return 1.6;
  }

  int _getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1400) return 4;
    if (width > 1000) return 3;
    if (width > 600) return 2;
    return 1;
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red[300],
          ),
          const SizedBox(height: 16),
          Text(
            'failedLoadUsers'.tr(),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _loadUsers,
            icon: const Icon(Icons.refresh),
            label: Text('retry'.tr()),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}