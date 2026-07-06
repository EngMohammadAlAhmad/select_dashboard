import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/themes/app_text_styles.dart';

class MenuEmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const MenuEmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const .all(5.0),
      decoration: BoxDecoration(
        borderRadius: AppRadius.overMedium,
        color: Theme.of(context).colorScheme.surface,
        border: .all(
          color: Colors.grey.withValues(alpha: 0.2),
          width: 1.0,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: .center,
          children: [
            Icon(
              icon,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: AppTextStyles.heading2(context).copyWith(
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: AppTextStyles.bodyMedium(context).copyWith(
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}