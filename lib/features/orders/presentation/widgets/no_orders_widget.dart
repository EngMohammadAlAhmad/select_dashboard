import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';

class NoOrdersWidget extends StatelessWidget {
  final String? selectedStatusFilter;
  final String? message;
  const NoOrdersWidget({super.key, this.selectedStatusFilter, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: .center,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 64.0,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16.0),
          Text(
            'noOrders'.tr(),
            style: Theme.of(context).textTheme.titleLarge!.copyWith(
              color: AppColors.grey,
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            selectedStatusFilter == 'all'
                ? 'noOrdersHint'.tr()
                : '${'no'.tr()} $selectedStatusFilter ${'orders'.tr()}',
            style: Theme.of(context).textTheme.titleMedium!.copyWith(
              color: AppColors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
