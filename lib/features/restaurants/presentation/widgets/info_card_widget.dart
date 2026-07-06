import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/themes/app_text_styles.dart';

class InfoCard extends StatelessWidget {
  final String title;
  final IconData titleIcon;
  final List<Widget> children;

  const InfoCard({
    super.key,
    required this.title,
    required this.titleIcon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: AppRadius.overMedium,
        border: .all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          // Card Header
          Container(
            padding: const .all(20.0),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                  width: 1.0,
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const .all(8.0),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: AppRadius.small,
                  ),
                  child: Icon(
                    titleIcon,
                    color: Theme.of(context).colorScheme.primary,
                    size: 20.0,
                  ),
                ),
                const SizedBox(width: 12.0),
                Text(
                  title,
                  style: AppTextStyles.heading3(context),
                ),
              ],
            ),
          ),

          // Card Content
          Padding(
            padding: const .all(20.0),
            child: Column(
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}
