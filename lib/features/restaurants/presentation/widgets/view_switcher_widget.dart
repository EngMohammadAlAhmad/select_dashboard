import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';

class ViewSwitcherWidget extends StatelessWidget {
  final String selectedView;
  final Function(String) onViewChanged;
  final bool isDark;

  const ViewSwitcherWidget({
    super.key,
    required this.selectedView,
    required this.onViewChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const .all(4.0),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.grey[850]
            : Colors.grey[200],
        borderRadius: AppRadius.medium,
      ),
      child: Row(
        children: [
          _buildTab(
            context,
            label:   'tables'.tr(),
            icon: Icons.table_restaurant,
            isSelected: selectedView == 'tables'.tr(),
          ),
          _buildTab(
            context,
            label: 'categories'.tr(),
            icon: Icons.category_rounded,
            isSelected: selectedView == 'categories'.tr(),
          ),
          _buildTab(
            context,
            label: 'details'.tr(),
            icon: Icons.info_outline,
            isSelected: selectedView == 'details'.tr(),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(
      BuildContext context, {
        required String label,
        required IconData icon,
        required bool isSelected,
      }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onViewChanged(label),
          borderRadius: AppRadius.small,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            padding: const .symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? (isDark ? Colors.grey[800] : Colors.white)
                  : Colors.transparent,
              borderRadius: AppRadius.small,
              boxShadow: isSelected
                  ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1),
                  blurRadius: 4.0,
                  offset: const Offset(0.0, 2.0),
                ),
              ]
                  : null,
            ),
            child: Row(
              mainAxisSize: .min,
              mainAxisAlignment: .center,
              spacing: 10.0,
              children: [
                Icon(
                  icon,
                  size: 20.0,
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : (isDark ? Colors.grey[400] : Colors.grey[600]),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14.0,
                    fontWeight: isSelected ? .w600 : .w500,
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : (isDark ? Colors.grey[400] : Colors.grey[600]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}