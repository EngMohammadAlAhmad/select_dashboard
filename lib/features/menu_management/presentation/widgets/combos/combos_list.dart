import 'package:flutter/material.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/error_widget.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/combos/combo_entity.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/combos/combo_item_card.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/combos/combos_empty_search_state.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/combos/compos_empty_state.dart';

class CombosList extends StatelessWidget {
  final BaseState<dynamic> state;
  final List<ComboEntity> filteredCombos;
  final int allCombosCount;
  final bool isLoadingMore;
  final ScrollController scrollController;
  final TextEditingController searchController;
  final VoidCallback loadCombos;
  final void Function(ComboEntity) onView;
  final void Function(ComboEntity) onEdit;
  final void Function(ComboEntity) onCopy;
  final void Function(ComboEntity) onDelete;
  final void Function(ComboEntity, bool) onAvailabilityChanged;

  const CombosList({
    super.key,
    required this.state,
    required this.filteredCombos,
    required this.allCombosCount,
    required this.isLoadingMore,
    required this.scrollController,
    required this.searchController,
    required this.loadCombos,
    required this.onView,
    required this.onEdit,
    required this.onCopy,
    required this.onDelete,
    required this.onAvailabilityChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (state.isLoading && allCombosCount == 0) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.isError && allCombosCount == 0) {
      return GeneralErrorWidget(
        message: state.errorMessage,
        onRetry: loadCombos,
      );
    }

    if (filteredCombos.isEmpty && searchController.text.isNotEmpty) {
      return const CombosEmptySearchState();
    }

    if (allCombosCount == 0) {
      return const CombosEmptyState();
    }

    return Stack(
      children: [
        ListView.separated(
          controller: scrollController,
          itemCount: filteredCombos.length + (isLoadingMore ? 1 : 0),
          separatorBuilder: (context, index) => const Divider(height: 0.0),
          itemBuilder: (context, index) {
            if (index >= filteredCombos.length) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(),
                ),
              );
            }

            final combo = filteredCombos[index];

            return ComboItemCard(
              combo: combo,
              onView: () => onView(combo),
              onEdit: () => onEdit(combo),
              onCopy: () => onCopy(combo),
              onDelete: () => onDelete(combo),
              onAvailabilityChanged: (value) => onAvailabilityChanged(combo, value),
            );
          },
        ),
        if (state.isLoading)
          Container(
            color: Colors.black.withValues(alpha: 0.1),
            child: const Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}