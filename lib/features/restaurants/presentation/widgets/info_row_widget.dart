import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/themes/app_text_styles.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';

class InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isDark;
  final bool isCopyable;
  final bool isClickable;
  final VoidCallback? onTap;

  const InfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.isDark,
    this.isCopyable = false,
    this.isClickable = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: .start,
        children: [
          // Icon
          Container(
            padding: const .all(8.0),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF334155)
                  : const Color(0xFFF1F5F9),
              borderRadius: AppRadius.small,
            ),
            child: Icon(
              icon,
              size: 18.0,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
            ),
          ),

          const SizedBox(width: 12.0),

          // Label and Value
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.textSecondary(context),
                ),
                const SizedBox(height: 4.0),
                isClickable
                    ? InkWell(
                  onTap: onTap,
                  child: Text(
                    value,
                    style: AppTextStyles.bodyMedium(context).copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                )
                    : Text(
                  value,
                  style: AppTextStyles.bodyMedium(context),
                ),
              ],
            ),
          ),

          // Copy Button
          if (isCopyable)
            IconButton(
              icon: const Icon(Icons.copy, size: 18.0),
              tooltip: 'Copy to clipboard',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: value));
                SnackbarService.show(context, message: 'Copied $label to clipboard');
              },
            ),
        ],
      ),
    );
  }
}