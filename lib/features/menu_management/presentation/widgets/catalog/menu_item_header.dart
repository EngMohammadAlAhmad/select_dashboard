import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/widgets/custom_text_field.dart';
import 'package:select_dashboard/core/widgets/custom_button.dart';

class MenuItemsHeader extends StatelessWidget {
  final bool isEnabled;
  final VoidCallback? onAddNewItem;

  const MenuItemsHeader({
    super.key,
    this.isEnabled = true,
    this.onAddNewItem,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40.0,
      child: Row(
        spacing: 10.0,
        mainAxisAlignment: .spaceBetween,
        children: [
          Expanded(
            child: CustomTextField(
              controller: TextEditingController(),
              hintText: 'search'.tr(),
              fillColor: Colors.white,
              enabled: true,
            ),
          ),
          CustomButton(
            text: 'addNewItem'.tr(),
            icon: Icons.add,
            onPressed: onAddNewItem,
            backgroundColor: AppColors.primary500,
          ),
        ],
      ),
    );
  }
}