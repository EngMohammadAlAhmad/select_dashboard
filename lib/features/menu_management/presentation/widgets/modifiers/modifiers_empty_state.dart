import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class ModifiersEmptyState extends StatelessWidget {
  const ModifiersEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: .center,
        children: [
          Icon(
            Icons.dashboard_customize_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'noModifiersGroupsYet'.tr(),
            style: TextStyle(
              fontSize: 20,
              fontWeight: .bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'createFirstModifiersGroup'.tr(),
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24.0),
        ],
      ),
    );
  }
}