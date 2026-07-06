import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/widgets/custom_button.dart';

class ModifiersSectionHeader extends StatelessWidget {
  final VoidCallback onAddModifier;

  const ModifiersSectionHeader({
    super.key,
    required this.onAddModifier,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const .symmetric(horizontal: 10.0),
      child: Row(
        mainAxisAlignment: .spaceBetween,
        children: [
          Column(
            crossAxisAlignment: .start,
            children: [
              Text(
                'modifiersGroups'.tr(),
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              Text(
                'modifiersGroupsHint'.tr(),
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: AppColors.secondaryTextLight,
                ),
              ),
            ],
          ),
          CustomButton(
            text: 'newModifierGroup'.tr(),
            icon: Icons.add,
            onPressed: onAddModifier,
            backgroundColor: AppColors.primary500,
          ),
        ],
      ),
    );
  }
}