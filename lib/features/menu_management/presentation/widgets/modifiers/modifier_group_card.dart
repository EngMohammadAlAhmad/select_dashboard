import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/widgets/delete_dialog.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/modifiers/modifier_group_entity.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/modifier_bloc/modifier_bloc.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/modifiers/add_modifier_dialog.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/modifiers/modifier_options_table.dart';

class ModifierGroupCard extends StatefulWidget {
  final ModifierGroupEntity group;
  final int restaurantId;

  const ModifierGroupCard({
    super.key,
    required this.group,
    required this.restaurantId,
  });

  @override
  State<ModifierGroupCard> createState() => _ModifierGroupCardState();
}

class _ModifierGroupCardState extends State<ModifierGroupCard> {
  bool _isExpanded = false;
  List<dynamic>? _options;
  bool _isLoadingOptions = false;
  final Map<int, bool> _optionActiveStates = {};

  ModifierGroupEntity get group => widget.group;

  void _toggleExpansion() {
    final wasExpanded = _isExpanded;

    setState(() {
      _isExpanded = !wasExpanded;
    });

    if (!wasExpanded && _options == null) {
      _fetchOptions();
    }
  }

  void _fetchOptions() {
    setState(() {
      _isLoadingOptions = true;
    });

    context.read<ModifierBloc>().add(
      GetModifiersByGroupEvent(groupId: group.id),
    );
  }

  void _toggleOptionActive(int optionId, bool currentValue) {
    // Optimistic update
    setState(() {
      _optionActiveStates[optionId] = !currentValue;
    });

    context.read<ModifierBloc>().add(
      UpdateModifierStatusEvent(
        id: optionId,
        isActive: !currentValue,
      ),
    );
  }

  bool _getOptionActiveState(int optionId, bool defaultValue) {
    return _optionActiveStates[optionId] ?? defaultValue;
  }

  void _handleOptionsState(BuildContext context, ModifierState state) {
    final optionsState = state as ModifiersOptionsState;

    if (optionsState.isSuccess) {
      setState(() {
        _options = optionsState.options ?? [];
        _isLoadingOptions = false;
      });
    }

    if (optionsState.isLoading) {
      setState(() {
        _isLoadingOptions = true;
      });
    }

    if (optionsState.isError) {
      setState(() {
        _isLoadingOptions = false;
      });

      SnackbarService.showError(
        context,
        message: '${'failedLoadOptions'.tr()} ${optionsState.errorMessage}',
      );
    }
  }

  @override
  void didUpdateWidget(covariant ModifierGroupCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.group.id != widget.group.id) {
      // Reset internal state for new group
      setState(() {
        _isExpanded = false;
        _options = null;
        _isLoadingOptions = false;
        _optionActiveStates.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ModifierBloc, ModifierState>(
      listenWhen: (previous, current) =>
      current is ModifiersOptionsState && current.groupId == group.id,
      listener: _handleOptionsState,
      child: BlocBuilder<ModifierBloc, ModifierState>(
        buildWhen: (previous, current) =>
        current is ModifierGroupDeletedState && current.groupId == group.id,
        builder: (context, state) {
          final isDeleting = state is ModifierGroupDeletedState &&
              state.groupId == group.id &&
              state.isLoading;

          return IgnorePointer(
            ignoring: isDeleting,
            child: Opacity(
              opacity: isDeleting ? 0.6 : 1.0,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: AppRadius.overMedium,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4.0,
                      offset: const Offset(0.0, 2.0),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Column(
                      children: [
                        _buildCardHeader(isDeleting),
                        if (_isExpanded && !isDeleting) _buildExpandedContent(),
                      ],
                    ),
                    if (isDeleting)
                      Positioned.fill(
                        child: Container(
                          color: Colors.white.withValues(alpha: 0.8),
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCardHeader(bool isDeleting) {
    return InkWell(
      borderRadius: AppRadius.overMedium,
      onTap: isDeleting ? null : _toggleExpansion,
      child: Padding(
        padding: const .symmetric(horizontal: 20.0, vertical: 10.0),
        child: Row(
          children: [
            Icon(
              Icons.drag_indicator,
              color: Colors.grey[400],
              size: 20.0,
            ),
            const SizedBox(width: 12.0),
            // Group name
            Expanded(
              child: Text(
                group.nameEn,
                style: const TextStyle(
                  fontSize: 16.0,
                  fontWeight: .w600,
                  color: Color(0xFF2D3142),
                ),
              ),
            ),

            // Selection type badge
            Container(
              padding: const .symmetric(
                horizontal: 10.0,
                vertical: 4.0,
              ),
              decoration: BoxDecoration(
                color: group.selectionType == 1
                    ? AppColors.blue.withValues(alpha: 0.1)
                    : Colors.grey.withValues(alpha: 0.1),
                borderRadius: AppRadius.overMedium,
              ),
              child: Text(
                group.selectionType == 1
                    ? 'multipleSelect'.tr()
                    : 'singleSelect'.tr(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: .w600,
                  color: group.selectionType == 1
                      ? AppColors.blue
                      : Colors.black54,
                ),
              ),
            ),
            const SizedBox(width: 12.0),
            // Linked items count
            Text(
              '${'linkedTo'.tr()} ${group.selectionType} ${'items'.tr()}',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(width: 12.0),
            // Edit button
            if (!isDeleting)
              IconButton(
                onPressed: _showEditModifierDialog,
                icon: SvgPicture.asset('assets/icons/edit_button.svg'),
                iconSize: 20,
                color: Colors.grey[600],
                padding: .zero,
                constraints: const BoxConstraints(),
              ),

            const SizedBox(width: 12),

            // Delete button
            if (!isDeleting)
              IconButton(
                onPressed: _showDeleteConfirmation,
                icon: SvgPicture.asset('assets/icons/delete_button.svg'),
                padding: .zero,
                constraints: const BoxConstraints(),
              ),

            const SizedBox(width: 12),

            // Expand/Collapse icon
            if (!isDeleting)
              Icon(
                _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: Colors.grey[600],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandedContent() {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.grey[200]!),
        ),
      ),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Padding(
            padding: const .symmetric(horizontal: 15.0, vertical: 10.0),
            child: Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                Text(
                  'optionsPreview'.tr(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: .w600,
                    color: Colors.grey[700],
                  ),
                ),
                TextButton.icon(
                  onPressed: _showAddOptionDialog,
                  icon: const Icon(Icons.add, size: 16, color: AppColors.primary),
                  label: Text(
                    'addOption'.tr(),
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: AppColors.primary,
                      fontWeight: .bold,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                  ),
                ),
              ],
            ),
          ),

          // Content based on loading/loaded state
          if (_isLoadingOptions)
            _buildOptionsLoadingState()
          else if (_options != null && _options!.isNotEmpty)
            ModifierOptionsTable(
              options: _options!,
              getOptionActiveState: _getOptionActiveState,
              onToggleOption: _toggleOptionActive,
            )
          else
            _buildNoOptionsState(),
        ],
      ),
    );
  }

  Widget _buildOptionsLoadingState() {
    return Container(
      padding: const .all(40.0),
      alignment: Alignment.center,
      child: const CircularProgressIndicator(),
    );
  }

  Widget _buildNoOptionsState() {
    return Container(
      padding: const .all(40.0),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 12),
          Text(
            'noOptions'.tr(),
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _showAddOptionDialog,
            icon: const Icon(Icons.add, size: 16),
            label: Text('addFirstOption'.tr()),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFE85D2F),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // Dialogs
  // ==========================================================

  void _showEditModifierDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<ModifierBloc>(),
        child: AlertDialog(
          title: const Text('Edit Modifier Group'),
          content: Text('Edit functionality for "${group.nameEn}" coming soon'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddOptionDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<ModifierBloc>(),
        child: BlocListener<ModifierBloc, ModifierState>(
          listener: (context, state) {
            if (state is ModifierAddedState &&
                state.isSuccess &&
                state.groupId == group.id) {
              // Refetch options to show the newly added one
              context.read<ModifierBloc>().add(
                GetModifiersByGroupEvent(groupId: group.id),
              );
            }
          },
          child: AddModifierOptionDialog(
            group: group,
            restaurantId: widget.restaurantId,
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<ModifierBloc>(),
        child: BlocListener<ModifierBloc, ModifierState>(
          // Close the confirmation dialog if deletion fails, so it
          // doesn't keep showing its loading/disabled state.
          listener: (context, state) {
            if (state is ModifierGroupDeletedState &&
                state.groupId == group.id &&
                state.isError) {
              Navigator.of(dialogContext).pop();
            }
          },
          child: CustomDeleteDialog<ModifierBloc, ModifierState>(
            itemName: group.nameEn,
            title: 'deleteModifierGroup'.tr(),
            message: 'deleteModifierGroupHint'.tr(),
            onDelete: () {
              context.read<ModifierBloc>().add(
                DeleteModifiersGroupEvent(
                  groupId: group.id,
                  restaurantId: widget.restaurantId,
                ),
              );
            },
            isLoadingCheck: (state) {
              return state is ModifierGroupDeletedState &&
                  state.groupId == group.id &&
                  state.isLoading;
            },
            isSuccessCheck: (state) {
              return state is ModifierGroupDeletedState &&
                  state.groupId == group.id &&
                  state.isSuccess;
            },
          ),
        ),
      ),
    );
  }
}