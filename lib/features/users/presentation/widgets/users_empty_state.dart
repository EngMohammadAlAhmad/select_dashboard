import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/features/users/presentation/widgets/add_user_dialog.dart';

class UsersEmptyState extends StatelessWidget {
  final int restaurantId;
  const UsersEmptyState({super.key, required this.restaurantId});

  void _openAddUserDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AddUserDialog(
        restaurantId: restaurantId,
      ),
    ).then((result) {
      if (result == true) {
        // context.read<UsersBloc>().add(LoadUsersEvent(...));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120.0,
            height: 120.0,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              shape: .circle,
            ),
            child: Icon(
              Icons.people_outline,
              size: 64.0,
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(height: 24.0),
          Text(
            'noUsers'.tr(),
            style: TextStyle(
              fontSize: 20.0,
              fontWeight: .w600,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            'noUsersHint'.tr(),
            style: TextStyle(
              fontSize: 14.0,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 32.0),
          ElevatedButton.icon(
            onPressed: () {
              _openAddUserDialog(context);
            },
            icon: const Icon(Icons.person_add),
            label: Text('addUser'.tr()),
            style: ElevatedButton.styleFrom(
              padding: const .symmetric(horizontal: 24.0, vertical: 14.0),
              shape: RoundedRectangleBorder(
                borderRadius: .circular(8.0),
              ),
            ),
          ),
        ],
      ),
    );
  }
}