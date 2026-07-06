import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/features/taxes/domain/entities/tax_type_entity.dart';

class TaxDetailsDialog extends StatelessWidget {
  final TaxTypeEntity taxType;

  const TaxDetailsDialog({
    super.key,
    required this.taxType,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.large,
      ),
      child: Container(
        width: 500.0,
        padding: const .all(24.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .end,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    width: 48.0,
                    height: 48.0,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: AppRadius.medium,
                    ),
                    child: Icon(
                      Icons.receipt_long_rounded,
                      color: AppColors.primary,
                      size: 24.0,
                    ),
                  ),
                  const SizedBox(width: 16.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(
                          'taxDetails'.tr(),
                          style: Theme.of(context).textTheme.titleLarge!.copyWith(
                            fontWeight: .bold,
                          ),
                        ),
                        const SizedBox(height: 4.0),
                        Text(
                          'viewTaxInfo'.tr(),
                          style: Theme.of(context).textTheme.bodySmall!.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  CircleAvatar(
                    backgroundColor: AppColors.secondary.withValues(alpha: 0.05),
                    child: IconButton(
                      icon: const Icon(Icons.close, color: AppColors.secondaryTextLight),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24.0),
              const Divider(),
              const SizedBox(height: 24.0),

              // Details Section
              _buildSection(
                context,
                title: 'basicInfo'.tr(),
                children: [
                  _buildDetailTile(
                    context,
                    icon: Icons.label_outline,
                    label: 'taxNameEn'.tr(),
                    value: taxType.name_en,
                  ),
                  const SizedBox(height: 16.0),
                  _buildDetailTile(
                    context,
                    icon: Icons.label_outline,
                    label: 'taxNameAr'.tr(),
                    value: taxType.name_ar,
                    isRtl: true,
                  ),
                  const SizedBox(height: 16.0),
                  _buildDetailTile(
                    context,
                    icon: Icons.qr_code_2_rounded,
                    label: 'taxCode'.tr(),
                    value: taxType.code,
                    valueStyle: const TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: .w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24.0),

              _buildSection(
                context,
                title: 'configuration'.tr(),
                children: [
                  _buildDetailTile(
                    context,
                    icon: Icons.calculate_outlined,
                    label: 'calcType'.tr(),
                    value: taxType.tax_calculation_type,
                    valueWidget: _buildCalculationTypeBadge(context),
                  ),
                  const SizedBox(height: 16.0),
                  _buildDetailTile(
                    context,
                    icon: Icons.toggle_on_outlined,
                    label: 'status'.tr(),
                    value: taxType.isActive ? 'active'.tr() : 'inActive'.tr(),
                    valueWidget: _buildStatusBadge(context),
                  ),
                ],
              ),

              const SizedBox(height: 32.0),

              // Actions
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('close'.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, {required String title, required List<Widget> children,}) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
            fontWeight: .bold,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 16.0),
        ...children,
      ],
    );
  }

  Widget _buildDetailTile(
      BuildContext context, {
        required IconData icon,
        required String label,
        required String value,
        Widget? valueWidget,
        TextStyle? valueStyle,
        bool isRtl = false,
      }) {
    return Container(
      padding: const .all(16.0),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: AppRadius.medium,
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            width: 36.0,
            height: 36.0,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: AppRadius.small,
            ),
            child: Icon(
              icon,
              size: 20.0,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 16.0),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4.0),
                valueWidget ?? Text(
                  value,
                  style: valueStyle ?? Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: .w600),
                  textDirection: isRtl ? .rtl : .ltr,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalculationTypeBadge(BuildContext context) {
    final isPercentage = taxType.tax_calculation_type.toUpperCase() == 'PERCENTAGE';
    final typeLabel = isPercentage ? 'percentage'.tr() : 'fixedLabel'.tr();
    final bgColor = isPercentage
        ? AppColors.blueAccent
        : AppColors.primary.withValues(alpha: 0.1);
    final textColor = isPercentage ? AppColors.blue2 : AppColors.primary;

    return Container(
      padding: const .symmetric(horizontal: 12.0, vertical: 6.0),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.overMedium,
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          Icon(
            isPercentage ? Icons.percent : Icons.attach_money,
            size: 16.0,
            color: textColor,
          ),
          const SizedBox(width: 6.0),
          Text(
            typeLabel,
            style: TextStyle(
              color: textColor,
              fontWeight: .w600,
              fontSize: 14.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context) {
    final statusText = taxType.isActive ? 'active'.tr() : 'inActive'.tr();
    final statusColor = taxType.isActive ? Colors.green : Colors.grey;
    final bgColor = taxType.isActive
        ? Colors.green.withValues(alpha: 0.1)
        : Colors.grey.withValues(alpha: 0.1);

    return Container(
      padding: const .symmetric(horizontal: 12.0, vertical: 6.0),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.overMedium,
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          Container(
            width: 8.0,
            height: 8.0,
            decoration: BoxDecoration(
              color: statusColor,
              shape: .circle,
            ),
          ),
          const SizedBox(width: 8.0),
          Text(
            statusText,
            style: TextStyle(
              color: statusColor,
              fontWeight: .w600,
              fontSize: 14.0,
            ),
          ),
        ],
      ),
    );
  }
}