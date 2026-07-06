import 'dart:math';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/features/tables/domain/entities/section_entity.dart';
import 'package:select_dashboard/features/tables/presentation/blocs/section/section_bloc.dart';

class TablesSectionSwitcher extends StatefulWidget {
  final String selectedView;
  final void Function(String view, int? sectionId) onChanged;

  const TablesSectionSwitcher({
    super.key,
    required this.selectedView,
    required this.onChanged,
  });

  @override
  State<TablesSectionSwitcher> createState() =>
      _TablesSectionSwitcherState();
}

class _TablesSectionSwitcherState extends State<TablesSectionSwitcher> {
  final ScrollController _scrollController = ScrollController();

  void _onDrag(PointerMoveEvent event) {
    if (!_scrollController.hasClients) return;

    final newOffset = _scrollController.offset - event.delta.dx;

    _scrollController.jumpTo(
      max(
        _scrollController.position.minScrollExtent,
        min(
          newOffset,
          _scrollController.position.maxScrollExtent,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.only(start: 1.0, end: 5.0),
      margin: const .symmetric(horizontal: 10.0),
      decoration: BoxDecoration(
        borderRadius: AppRadius.overMedium,
        color: Theme.of(context).colorScheme.surface,
      ),
      clipBehavior: Clip.none,
      child: BlocBuilder<SectionsBloc, BaseState<List<SectionEntity>>>(
        builder: (context, state) {
          if (state.isLoading) {
            return const SizedBox(
              height: 45.0,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final sections = state.data ?? [];

          return SizedBox(
            height: 45.0,
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerMove: _onDrag,
              child: Listener(
                behavior: HitTestBehavior.translucent,
                onPointerMove: _onDrag,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  physics: const NeverScrollableScrollPhysics(),
                  child: Row(
                    mainAxisSize: .min,
                    children: [
                      _button(context, 'restaurant'.tr(), null),
                      ...sections.map(
                            (section) => _button(
                          context,
                          section.nameEn,
                          section.id,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _button(BuildContext context, String label, int? sectionId) {
    final isSelected = widget.selectedView == label;

    return Padding(
      padding: const .symmetric(horizontal: 5.0),
      child: ElevatedButton(
        onPressed: () => widget.onChanged(label, sectionId),
        style: ElevatedButton.styleFrom(
          fixedSize: const Size.fromHeight(35.0),
          padding: const .symmetric(horizontal: 15.0),
          elevation: isSelected ? 2 : 0,
          backgroundColor: isSelected
              ? Theme.of(context).colorScheme.secondary
              : Theme.of(context).colorScheme.surface,
          foregroundColor: isSelected
              ? Theme.of(context).colorScheme.surface
              : Theme.of(context).colorScheme.onSecondary,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.medium,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 16.0),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
