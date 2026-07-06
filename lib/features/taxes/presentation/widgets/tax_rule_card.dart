import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/delete_dialog.dart';
import 'package:select_dashboard/features/taxes/domain/entities/tax_rule_entity.dart';
import 'package:select_dashboard/features/taxes/presentation/blocs/tax/tax_bloc.dart';
import 'package:select_dashboard/features/taxes/presentation/widgets/add_tax_rule_dialog.dart';

class TaxRuleCard extends StatelessWidget {
  final TaxRuleEntity taxRuleEntity;
  final int restaurantId;
  final int taxTypeId;
  final VoidCallback onRefresh;

  const TaxRuleCard({
    super.key,
    required this.taxRuleEntity,
    required this.restaurantId,
    required this.taxTypeId,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppRadius.medium,
        hoverColor: AppColors.primary.withValues(alpha: 0.04),
        splashColor: AppColors.primary.withValues(alpha: 0.08),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Colors.grey.shade200, width: 1.0),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: 2, child: _buildRate(context)),
              const SizedBox(width: 16.0),
              Expanded(flex: 3, child: _buildAppliesTo(context)),
              const SizedBox(width: 16.0),
              Expanded(flex: 3, child: _buildAvailabilityPeriod(context)),
              const SizedBox(width: 16.0),
              Expanded(flex: 2, child: _buildStatus(context)),
              const SizedBox(width: 12.0),
              Expanded(flex: 2, child: _buildActions(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRate(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: AppColors.blueAccent.withValues(alpha: 0.12),
        borderRadius: AppRadius.medium,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.percent, size: 16.0, color: AppColors.blue2),
          const SizedBox(width: 6.0),
          Flexible(
            child: Text(
              '${taxRuleEntity.rate}%',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.blue2,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppliesTo(BuildContext context) {
    final appliesToAll = taxRuleEntity.appliesToAllItems;
    final label = appliesToAll ? 'allItems'.tr() : 'specificCategory'.tr();
    final icon = appliesToAll ? Icons.widgets : Icons.category;

    return Row(
      children: [
        Container(
          width: 36.0,
          height: 36.0,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: AppRadius.small,
          ),
          child: Icon(
            icon,
            color: AppColors.primary,
            size: 18.0,
          ),
        ),
        const SizedBox(width: 10.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (!appliesToAll && taxRuleEntity.categoryId != null)
                Text(
                  '${'categoryId'.tr()}: ${taxRuleEntity.categoryId}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[500],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAvailabilityPeriod(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');

    DateTime? fromDate;
    DateTime? untilDate;

    try {
      fromDate = DateTime.parse(taxRuleEntity.availableFrom);
      untilDate = DateTime.parse(taxRuleEntity.availableUntil);
    } catch (e) {
      // Handle parse error
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(Icons.calendar_today, size: 14.0, color: Colors.grey[600]),
            const SizedBox(width: 6.0),
            Text(
              fromDate != null ? dateFormat.format(fromDate) : 'N/A',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4.0),
        Row(
          children: [
            Icon(Icons.arrow_forward, size: 12.0, color: Colors.grey[400]),
            const SizedBox(width: 6.0),
            Text(
              untilDate != null ? dateFormat.format(untilDate) : 'N/A',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatus(BuildContext context) {
    final isActive = taxRuleEntity.isActive;
    final statusText = isActive ? 'active'.tr() : 'inActive'.tr();
    final statusColor = isActive ? Colors.green : Colors.grey;
    final bgColor = isActive
        ? Colors.green.withValues(alpha: 0.12)
        : Colors.grey.withValues(alpha: 0.12);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.overMedium,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8.0,
            height: 8.0,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8.0),
          Flexible(
            child: Text(
              statusText,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: statusColor,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: 10.0,
      children: [
        _buildActionButton(
          iconPath: 'assets/icons/edit_small.svg',
          onTap: () => _showEditDialog(context),
          tooltip: 'edit'.tr(),
        ),
        _buildActionButton(
          iconPath: 'assets/icons/delete_small.svg',
          onTap: () => _showDeleteConfirmation(context),
          tooltip: 'delete'.tr(),
          color: Colors.red[400],
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String iconPath,
    required VoidCallback onTap,
    required String tooltip,
    Color? color,
  }) {
    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 300),
      child: IconButton(
        onPressed: onTap,
        icon: SvgPicture.asset(
          iconPath,
          width: 18.0,
          colorFilter: color != null ? ColorFilter.mode(
            color,
            BlendMode.srcIn,
          ) : null,
        ),
        hoverColor: iconPath.contains('delete')
            ? Colors.red.withValues(alpha: 0.1)
            : null,
      ),
    );
  }

  void _showEditDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<TaxBloc>(),
        child: AddTaxRuleDialog(
          restaurantId: restaurantId,
          taxTypeId: taxTypeId,
          existingRule: taxRuleEntity,
        ),
      ),
    ).then((result) {
      if (result != null && result['success'] == true) {
        onRefresh();
      }
    });
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<TaxBloc>(),
        child: CustomDeleteDialog<TaxBloc, BaseState<dynamic>>(
          itemName: '${'ruleWithValue'.tr()} ${taxRuleEntity.rate}%',
          title: 'deleteRule'.tr(),
          message: '${'areYouSure'.tr()} ',
          onDelete: () {
            context.read<TaxBloc>().add(
              DeleteTaxRuleEvent(
                id: taxRuleEntity.id,
                restaurantId: restaurantId,
                taxTypeId: taxTypeId,
              ),
            );
          },
          isLoadingCheck: (state) => state.isLoading,
          isSuccessCheck: (state) => state.isSuccess,
        ),
      ),
    ).then((_) => onRefresh());
  }
}