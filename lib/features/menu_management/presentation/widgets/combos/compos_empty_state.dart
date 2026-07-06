import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class CombosEmptyState extends StatelessWidget {
  const CombosEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.restaurant_menu_outlined, size: 80.0, color: Colors.grey.shade400),
          const SizedBox(height: 16.0),
          Text(
            'noCombos'.tr(),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            'startCreatingCombos'.tr(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}