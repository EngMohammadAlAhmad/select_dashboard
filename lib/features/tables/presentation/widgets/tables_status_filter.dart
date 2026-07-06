import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';

class TablesStatusFilter extends StatelessWidget {
  final int totalCount;
  final int availableCount;
  final int occupiedCount;
  final int reservedCount;
  final int? selectedStatus; // null = All, 0 = Occupied, 1 = Available, 2 = Reserved
  final ValueChanged<int?> onStatusChanged;

  const TablesStatusFilter({
    super.key,
    required this.totalCount,
    required this.availableCount,
    required this.occupiedCount,
    required this.reservedCount,
    required this.selectedStatus,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .symmetric(horizontal: 10.0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _item(
              context,
              'allResults'.tr(),
              totalCount,
              isSelected: selectedStatus == null,
              onTap: () => onStatusChanged(null),
            ),
            _item(
              context,
              'available'.tr(),
              availableCount,
              statusColor: AppColors.successLight,
              isSelected: selectedStatus == 1,
              onTap: () => onStatusChanged(1),
            ),
            _item(
              context,
              'occupied'.tr(),
              occupiedCount,
              statusColor: AppColors.primary,
              isSelected: selectedStatus == 0,
              onTap: () => onStatusChanged(0),
            ),
            _item(
              context,
              'reserved'.tr(),
              reservedCount,
              statusColor: AppColors.secondary,
              isSelected: selectedStatus == 2,
              onTap: () => onStatusChanged(2),
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(
      BuildContext context,
      String name,
      int value, {
        Color? statusColor,
        required bool isSelected,
        required VoidCallback onTap,
      }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 30.0,
        margin: const .symmetric(horizontal: 5.0),
        padding: const .symmetric(vertical: 1.0, horizontal: 10.0),
        decoration: BoxDecoration(
          borderRadius: AppRadius.medium,
          color: isSelected
              ? Theme.of(context).colorScheme.secondary
              : Theme.of(context).colorScheme.surface,
          border: isSelected
              ? .all(
            color: Theme.of(context).colorScheme.secondary,
            width: 2.0,
          )
              : null,
        ),
        child: Row(
          children: [
            if (statusColor != null)
              CircleAvatar(
                radius: 4,
                backgroundColor: statusColor,
              ),
            if (statusColor != null) const SizedBox(width: 5),
            Text(
              '$name : $value',
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: isSelected ? Colors.white : null,
                fontWeight: isSelected ? .bold : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}