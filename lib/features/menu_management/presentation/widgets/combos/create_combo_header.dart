import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';

class CreateComboHeader extends StatelessWidget {
  const CreateComboHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .symmetric(horizontal: 5.0),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: .start,
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    hoverColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    child: Text('combo'.tr(), style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Colors.grey)),
                  ),
                  Text(' > ${'createNewCombo'.tr()}', style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppColors.secondary)),
                ],
              ),
              Text('createNewCombo'.tr(), style: Theme.of(context).textTheme.displayMedium!.copyWith(color: AppColors.secondary)),
            ],
          ),
        ],
      ),
    );
  }
}
