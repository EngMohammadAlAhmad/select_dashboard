import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:select_dashboard/core/widgets/error_widget.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/modifiers/modifier_group_entity.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/modifier_bloc/modifier_bloc.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/modifiers/modifier_group_card.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/modifiers/modifiers_empty_state.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/modifiers/modifiers_section_header.dart';
import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';
import 'package:select_dashboard/features/restaurants/presentation/cubits/selected_restaurant_cubit.dart';

class ModifiersSectionScreen extends StatefulWidget {
  final int restaurantId;
  final VoidCallback onAddModifier;

  const ModifiersSectionScreen({
    super.key,
    required this.restaurantId,
    required this.onAddModifier,
  });

  @override
  State<ModifiersSectionScreen> createState() => _ModifiersSectionScreenState();
}

class _ModifiersSectionScreenState extends State<ModifiersSectionScreen> {
  final ScrollController _scrollController = ScrollController();
  final Map<int, bool> _expandedStates = {};
  final Map<int, List<dynamic>> _groupOptions = {}; // Cache options per group
  final Map<int, bool> _loadingOptions = {}; // Track loading state per group
  final Map<int, Map<int, bool>> _optionActiveStates = {}; // Optimistic UI state

  int? _currentRestaurantId;

  @override
  void initState() {
    super.initState();
    _currentRestaurantId = widget.restaurantId;
    _initializeData();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _initializeData() {
    context.read<ModifierBloc>().add(
      GetModifiersGroupsEvent(
        restaurantId: widget.restaurantId,
        pageNumber: 1,
      ),
    );
  }

  void _handleRestaurantChange(int newRestaurantId) {
    // Clear all local state
    setState(() {
      _currentRestaurantId = newRestaurantId;
      _expandedStates.clear();
      _groupOptions.clear();
      _loadingOptions.clear();
      _optionActiveStates.clear();
    });

    // Fetch new data for the new restaurant using the NEW restaurant ID
    context.read<ModifierBloc>().add(
      GetModifiersGroupsEvent(
        restaurantId: newRestaurantId,
        pageNumber: 1,
      ),
    );
  }

  void _onScroll() {
    if (_isBottom) {
      final state = context.read<ModifierBloc>().state;

      // Only load more if we're in GroupsState and haven't reached max
      if (state is ModifiersGroupsState) {
        final groupsState = state.state;
        if (!groupsState.isLoading && !(groupsState.hasReachedMax ?? false)) {
          context.read<ModifierBloc>().add(
            GetModifiersGroupsEvent(
              restaurantId: _currentRestaurantId ?? widget.restaurantId,
              pageNumber: 2,
            ),
          );
        }
      }
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9); // Trigger at 90% scroll
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SelectedRestaurantCubit, RestaurantEntity?>(
      listenWhen: (previous, current) =>
      previous?.id != current?.id && current?.id != null,
      listener: (context, restaurant) {
        if (restaurant?.id != null && restaurant!.id != _currentRestaurantId) {
          _handleRestaurantChange(restaurant.id!);
        }
      },
      child: BlocConsumer<ModifierBloc, ModifierState>(
        listener: (context, state) {
          // Handle options fetched successfully
          if (state is ModifiersOptionsState && state.isSuccess) {
            final groupId = state.groupId;
            final options = state.options ?? [];

            setState(() {
              _groupOptions[groupId] = options;
              _loadingOptions[groupId] = false;
            });
          }
          // Handle options loading
          if (state is ModifiersOptionsState && state.isLoading) {
            setState(() {
              _loadingOptions[state.groupId] = true;
            });
          }
          // Handle options error
          if (state is ModifiersOptionsState && state.isError) {
            setState(() {
              _loadingOptions[state.groupId] = false;
            });

            SnackbarService.showError(context, message: '${'failedLoadOptions'.tr()} ${state.errorMessage}');
          }

          // Handle deletion success
          if (state is ModifierGroupDeletedState && state.isSuccess) {
            // Remove local state for the deleted group
            setState(() {
              _expandedStates.remove(state.groupId);
              _groupOptions.remove(state.groupId);
              _loadingOptions.remove(state.groupId);
              _optionActiveStates.remove(state.groupId);
            });

            SnackbarService.showSuccess(context, message: state.state.message ?? 'successDelete'.tr());
          }

          // Handle deletion error
          if (state is ModifierGroupDeletedState && state.isError) {
            SnackbarService.showError(context, message: '${'failedToDelete'.tr()} ${state.errorMessage}');
          }

          // Handle status update error
          if (state is ModifiersStatusUpdatedState && state.isError) {
            SnackbarService.showError(context, message: '${'failedToUpdateStatus'.tr()} ${state.errorMessage}');

          }
        },
        buildWhen: (previous, current) {
          // Rebuild for groups state changes
          return current is ModifiersGroupsState ||
              current is ModifiersInitial ||
              (current is ModifierGroupDeletedState && current.isSuccess);
        },
        builder: (context, state) {
          return Column(
            children: [
              ModifiersSectionHeader(onAddModifier: widget.onAddModifier),
              Expanded(
                child: _buildContent(state),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContent(ModifierState state) {
    // Handle initial state
    if (state is ModifiersInitial) {
      return const SizedBox.shrink();
    }

    // Handle groups state
    if (state is ModifiersGroupsState) {
      final groupsState = state.state;

      // Initial loading
      if (groupsState.isLoading &&
          (groupsState.data == null || groupsState.data!.isEmpty)) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      // Error with no data
      if (groupsState.isError &&
          (groupsState.data == null || groupsState.data!.isEmpty)) {
        return GeneralErrorWidget(
          message: groupsState.errorMessage,
          onRetry: _initializeData,
        );
      }

      // Empty state
      if (groupsState.data == null || groupsState.data!.isEmpty) {
        return ModifiersEmptyState();
      }

      // Success with data
      return _buildModifiersList(
        groupsState.data!,
        groupsState.hasReachedMax ?? false,
        groupsState.isLoading, // Pass loading state for pagination
      );
    }

    // Handle deletion success - this will trigger a rebuild with the new groups list
    if (state is ModifierGroupDeletedState) {
      // The deletion listener will have already updated the UI
      // We'll get the current groups state to rebuild the list
      final blocState = context.read<ModifierBloc>().state;
      if (blocState is ModifiersGroupsState) {
        final groupsState = blocState.state;

        if (groupsState.data == null || groupsState.data!.isEmpty) {
          return ModifiersEmptyState();
        }

        return _buildModifiersList(
          groupsState.data!,
          groupsState.hasReachedMax ?? false,
          groupsState.isLoading,
        );
      }
    }

    return ModifiersEmptyState();
  }

  Widget _buildModifiersList(List<ModifierGroupEntity> modifierGroups, bool hasReachedMax, bool isLoadingMore) {
    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.all(10.0), // Note: added EdgeInsets. if you have an extension, keep your original syntax
      itemCount: modifierGroups.length + (isLoadingMore || !hasReachedMax ? 1 : 0),
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        // Show loading indicator at the bottom
        if (index >= modifierGroups.length) {
          if (isLoadingMore) {
            return _buildLoadingIndicator();
          } else if (!hasReachedMax) {
            return const SizedBox.shrink();
          }
          return const SizedBox.shrink();
        }

        return ModifierGroupCard(
          key: ValueKey(modifierGroups[index].id),
          group: modifierGroups[index],
          restaurantId: widget.restaurantId,
        );
      },
    );
  }

  Widget _buildLoadingIndicator() {
    return Container(
      padding: const .all(20),
      alignment: Alignment.center,
      child: const CircularProgressIndicator(),
    );
  }

}