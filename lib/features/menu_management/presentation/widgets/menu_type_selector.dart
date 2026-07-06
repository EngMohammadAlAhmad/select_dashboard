import 'dart:math';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:select_dashboard/core/themes/app_radius.dart';

class MenuTypeSelector extends StatefulWidget {
  final String selectedView;
  final void Function(String view, int? sectionId) onChanged;

  const MenuTypeSelector({
    super.key,
    required this.selectedView,
    required this.onChanged,
  });

  @override
  State<MenuTypeSelector> createState() => _MenuTypeSelectorState();
}

class _MenuTypeSelectorState extends State<MenuTypeSelector> {
  final ScrollController _scrollController = ScrollController();

  static final List<String> _menuTypes = [
    'catalog'.tr(),
    'modifiers'.tr(),
    'combos'.tr(),
  ];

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
      padding: const EdgeInsetsDirectional.only(start: 1.0, end: 1.0),
      margin: const .symmetric(horizontal: 10.0),
      decoration: BoxDecoration(
        borderRadius: AppRadius.extra2Large,
        color: Theme.of(context).colorScheme.surface,
      ),
      clipBehavior: Clip.none,
      child: SizedBox(
        height: 50.0,
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerMove: _onDrag,
          child: SingleChildScrollView(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            child: Row(
              mainAxisSize: .min,
              children: _menuTypes
                  .map((label) => _button(context, label))
                  .toList(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _button(BuildContext context, String label) {
    final bool isSelected = widget.selectedView == label;

    return Padding(
      padding: const .symmetric(horizontal: 5.0),
      child: ElevatedButton(
        onPressed: () => widget.onChanged(label, null),
        style: ElevatedButton.styleFrom(
          fixedSize: const Size.fromHeight(40.0),
          padding: const .symmetric(horizontal: 15.0),
          elevation: isSelected ? 2 : 0,
          backgroundColor: isSelected
              ? Theme.of(context).colorScheme.secondary
              : Theme.of(context).colorScheme.surface,
          foregroundColor: isSelected
              ? Theme.of(context).colorScheme.surface
              : Theme.of(context).colorScheme.onSecondary,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.extraLarge,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16.0),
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
