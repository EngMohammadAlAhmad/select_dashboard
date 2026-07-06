import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/features/users/presentation/widgets/add_user_dialog.dart';

class UsersHeader extends StatefulWidget {
  final Function()? onCreateUser;
  final int restaurantId;

  const UsersHeader({
    super.key,
    this.onCreateUser,
    required this.restaurantId,
  });

  @override
  State<UsersHeader> createState() => _UsersHeaderState();
}

class _UsersHeaderState extends State<UsersHeader> {

  void _openAddUserDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AddUserDialog(
        restaurantId: widget.restaurantId,
      ),
    ).then((result) {
      // Optionally refresh the user list if the dialog returned true
      if (result == true) {
        // TODO: Trigger a refresh of the users list
        // context.read<UsersBloc>().add(LoadUsersEvent(...));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'userManagement'.tr(),
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                color: AppColors.secondary,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(
              height: 45.0,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.person_add),
                onPressed: _openAddUserDialog,
                label: Text('addNewUser'.tr()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary500,
                  disabledBackgroundColor: Colors.grey.shade300,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'userManagementHint'.tr(),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}