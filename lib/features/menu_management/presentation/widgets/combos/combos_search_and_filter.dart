import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/widgets/custom_text_field.dart';

class CombosSearchAndFilter extends StatelessWidget {
  final int allCombosCount;
  final TextEditingController searchController;

  const CombosSearchAndFilter({
    super.key,
    required this.allCombosCount,
    required this.searchController,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Row(
          children: [
            Text(
              'allCombos'.tr(),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8.0),
            Text(
              '($allCombosCount)',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
        const Spacer(),
        SizedBox(
          width: 300.0,
          height: 33.0,
          child: CustomTextField(
            controller: searchController,
            hintText: 'searchCombos'.tr(),
            onChanged: (value) {},
            fillColor: Colors.white,
            borderColor: Colors.grey.withValues(alpha: 0.2),
            prefixIcon: const Icon(Icons.search, color: Colors.grey),
          ),
        ),
        const SizedBox(width: 12.0),
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.filter_alt_outlined, size: 18.0, color: Colors.grey),
          label: Text('filter'.tr(), style: Theme.of(context).textTheme.bodySmall),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 7.0),
            side: BorderSide(color: Colors.grey.withValues(alpha: 0.4), width: 0.5),
            shape: RoundedRectangleBorder(borderRadius: AppRadius.medium),
          ),
        ),
      ],
    );
  }
}