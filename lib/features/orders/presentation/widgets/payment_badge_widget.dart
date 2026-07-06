import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';

class PaymentBadgeWidget extends StatelessWidget {
  final bool isPaid;
  final String? paymentMethod;

  const PaymentBadgeWidget({
    super.key,
    required this.isPaid,
    required this.paymentMethod,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isPaid
        ? Colors.green.withValues(alpha: 0.1)
        : Colors.red.withValues(alpha: 0.1);

    final iconColor = isPaid ? Colors.green : Colors.red;

    final textColor = isPaid
        ? Colors.green.shade700
        : Colors.red.shade700;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 1.0),
      decoration: BoxDecoration(
        borderRadius: AppRadius.medium,
        color: bgColor,
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          Icon(
            isPaid ? Icons.check : Icons.close,
            size: 16.0,
            color: iconColor,
          ),
          const SizedBox(width: 6.0),
          Text(
            isPaid
                ? '${'paid'.tr()}${': $paymentMethod'}'
                : 'unpaid'.tr(),
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}