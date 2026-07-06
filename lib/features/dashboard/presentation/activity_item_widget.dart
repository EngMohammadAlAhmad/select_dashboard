import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_text_styles.dart';

class ActivityItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final String time;
  final IconData icon;

  const ActivityItem({
    super.key,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
          child: Icon(
            icon,
            color: Theme.of(context).colorScheme.primary,
            size: 20.0,
          ),
        ),
        const SizedBox(width: 16.0),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(
                title,
                style: AppTextStyles.bodyMedium(context).copyWith(
                  fontWeight: .w600,
                ),
              ),
              const SizedBox(height: 4.0),
              Text(
                subtitle,
                style: AppTextStyles.textSecondary(context),
              ),
            ],
          ),
        ),
        Text(
          time,
          style: AppTextStyles.caption(context),
        ),
      ],
    );
  }
}