import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/widgets/custom_button.dart';

class CombosSectionHeader extends StatelessWidget {
  final int? currentRestaurantId;
  final VoidCallback onCreateNewCombo;

  const CombosSectionHeader({
    super.key,
    required this.currentRestaurantId,
    required this.onCreateNewCombo,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'combosManagement'.tr(),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4.0),
            Text(
              'createAndManageCombos'.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        CustomButton(
          text: 'createNewCombo'.tr(),
          icon: Icons.add,
          onPressed: currentRestaurantId != null ? onCreateNewCombo : null,
          backgroundColor: AppColors.primary500,
        ),
      ],
    );
  }
}