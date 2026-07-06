import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';

class ConfirmStatusChangeDialog extends StatelessWidget {
  final String orderTitle;
  final String currentStatus;
  final String newStatus;
  final String confirmButtonText;

  const ConfirmStatusChangeDialog({
    super.key,
    required this.orderTitle,
    required this.currentStatus,
    required this.newStatus,
    required this.confirmButtonText,
  });

  static Future<bool?> show({
    required BuildContext context,
    required String orderTitle,
    required String currentStatus,
    required String newStatus,
    required String confirmButtonText,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ConfirmStatusChangeDialog(
        orderTitle: orderTitle,
        currentStatus: currentStatus,
        newStatus: newStatus,
        confirmButtonText: confirmButtonText,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        'confirmAction'.tr(),
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: .w600,
          color: const Color(0xFF2D2D2D),
        ),
      ),
      content: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: [
          Text(
            '${'order'.tr()} #$orderTitle',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: .w500,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${'areYouSureChangeStatus'.tr()} "$currentStatus" ${'to'.tr()} "$newStatus"?',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(
            foregroundColor: Colors.grey.shade600,
            padding: const .symmetric(horizontal: 16, vertical: 12),
          ),
          child: Text('cancel'.tr()),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF15A29),
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const .symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.small,
            ),
          ),
          child: Text(confirmButtonText),
        ),
      ],
    );
  }
}