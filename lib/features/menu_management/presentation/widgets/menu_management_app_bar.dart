import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';

class MenuManagementAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MenuManagementAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.01),
      title: Text('menuManagement'.tr(), style: Theme.of(context).textTheme.displayLarge!.copyWith(color: AppColors.secondary)),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}