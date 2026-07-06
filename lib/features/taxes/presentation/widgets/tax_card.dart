import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/delete_dialog.dart';
import 'package:select_dashboard/features/taxes/domain/entities/tax_type_entity.dart';
import 'package:select_dashboard/features/taxes/presentation/blocs/tax/tax_bloc.dart';
import 'package:select_dashboard/features/taxes/presentation/widgets/tax_details_dialog.dart';
import 'package:select_dashboard/features/taxes/presentation/widgets/tax_edit_dialog.dart';

class TaxCard extends StatelessWidget {
  final TaxTypeEntity taxTypeEntity;
  final int restaurantId;
  final VoidCallback? onTap;

  const TaxCard({
    super.key,
    required this.taxTypeEntity,
    required this.restaurantId,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final showCode = width > 900;
        final showActions = width > 750;
        final showCalculationType = width > 550;

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap ?? () {
              final encodedName = Uri.encodeComponent(taxTypeEntity.name_en);
              print(taxTypeEntity.id);
              context.go(
                '/taxes/rules/$encodedName',
                extra: {'id': taxTypeEntity.id}, // Pass ID as extra
              );
            },
            borderRadius: AppRadius.medium,
            hoverColor: AppColors.primary.withValues(alpha: 0.04),
            splashColor: AppColors.primary.withValues(alpha: 0.08),
            child: Container(
              padding: const .symmetric(horizontal: 20.0, vertical: 14.0),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade200, width: 1.0),
                ),
              ),
              child: Row(
                crossAxisAlignment: .center,
                children: [
                  Expanded(
                    flex: _getNameFlex(showCalculationType),
                    child: _buildTaxName(context),
                  ),

                  // Calculation Type
                  if (showCalculationType) ...[
                    const SizedBox(width: 16.0),
                    Expanded(flex: 1, child: _buildCalculationType(context)),
                  ],

                  // Tax Code
                  if (showCode) ...[
                    const SizedBox(width: 16.0),
                    Expanded(flex: 2, child: _buildTaxCode(context)),
                  ],

                  // Status
                  const SizedBox(width: 16.0),
                  Expanded(flex: 2, child: _buildStatus(context)),

                  // Actions
                  const SizedBox(width: 12.0),
                  if (showActions)
                    Expanded(flex: 2, child: _buildActions(context))
                  else
                    _buildOverflowMenu(context),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  int _getNameFlex(bool showCalculationType) => showCalculationType ? 3 : 4;

  Widget _buildTaxName(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44.0,
          height: 44.0,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: AppRadius.medium,
          ),
          child: Icon(
            Icons.receipt_long_rounded,
            color: AppColors.primary,
            size: 22.0,
          ),
        ),
        const SizedBox(width: 14.0),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            mainAxisSize: .min,
            children: [
              Text(
                taxTypeEntity.name_en,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: .w600,
                  color: Colors.grey[800],
                ),
                maxLines: 1,
                overflow: .ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                taxTypeEntity.name_ar,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[500],
                  fontWeight: .w400,
                ),
                maxLines: 1,
                overflow: .ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCalculationType(BuildContext context) {
    final isPercentage = taxTypeEntity.tax_calculation_type.toUpperCase() == 'PERCENTAGE';
    final typeLabel = isPercentage ? 'percentage'.tr() : 'fixed'.tr();
    final icon = isPercentage ? Icons.percent : Icons.attach_money;
    final bgColor = isPercentage
        ? AppColors.blueAccent.withValues(alpha: 0.12)
        : AppColors.primary.withValues(alpha: 0.12);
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
          Icon(icon, size: 16.0, color: textColor),
          const SizedBox(width: 6.0),
          Flexible(
            child: Text(
              typeLabel,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: textColor,
                fontWeight: .w600,
              ),
              overflow: .ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaxCode(BuildContext context) {
    return Container(
      padding: const .symmetric(horizontal: 12.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: AppRadius.medium,
      ),
      child: Text(
        taxTypeEntity.code.toUpperCase(),
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Colors.grey[700],
          fontWeight: .w500,
        ),
        maxLines: 1,
        overflow: .ellipsis,
      ),
    );
  }

  Widget _buildStatus(BuildContext context) {
    final isActive = taxTypeEntity.isActive;
    final statusText = isActive ? 'active'.tr() : 'inActive'.tr();
    final statusColor = isActive ? Colors.green : Colors.grey;
    final bgColor = isActive ? Colors.green.withValues(alpha: 0.12) : Colors.grey.withValues(alpha: 0.12);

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
          Flexible(
            child: Text(
              statusText,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: statusColor,
                fontWeight: .w600,
              ),
              overflow: .ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Row(
      mainAxisSize: .min,
      mainAxisAlignment: .end,
      spacing: 10.0,
      children: [
        _buildActionButton(
          iconPath: 'assets/icons/view_small.svg',
          onTap: () => _showTaxDetailsDialog(context),
          tooltip: 'viewDetails'.tr(),
        ),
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

  void _showEditDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => BlocProvider.value(
        value: context.read<TaxBloc>(),
        child: TaxEditDialog(
          taxTypeEntity: taxTypeEntity,
          restaurantId: restaurantId,
        ),
      ),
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
          colorFilter: color != null ? .mode(
            color,
                .srcIn,
          ) : null,
        ),
        hoverColor: iconPath.contains('delete') ? Colors.red.withValues(alpha: 0.1) : null,
      ),
    );
  }

  Widget _buildOverflowMenu(BuildContext context) {
    return PopupMenuButton<String>(
      icon: Container(
        padding: const .all(8.0),
        decoration: BoxDecoration(
          borderRadius: .circular(8.0),
          color: Colors.grey[100],
        ),
        child: Icon(Icons.more_vert, color: Colors.grey[700], size: 20.0),
      ),
      offset: const Offset(0.0, 40.0),
      shape: RoundedRectangleBorder(borderRadius: .circular(12.0)),
      itemBuilder: (context) => [
        _buildPopupItem(
          iconPath: 'assets/icons/view_small.svg',
          label: 'viewDetails'.tr(),
          onTap: () => _showTaxDetailsDialog(context),
        ),
        _buildPopupItem(
          iconPath: 'assets/icons/edit_small.svg',
          label: 'edit'.tr(),
          onTap: () => _showEditDialog(context),
        ),
        const PopupMenuDivider(height: 8.0),
        _buildPopupItem(
          iconPath: 'assets/icons/delete_small.svg',
          label: 'delete'.tr(),
          color: Colors.red[400],
          onTap: () => _showDeleteConfirmation(context),
        ),
      ],
    );
  }

  PopupMenuItem<String> _buildPopupItem({
    required String iconPath,
    required String label,
    Color? color,
    VoidCallback? onTap,
  }) {
    return PopupMenuItem(
      value: label.toLowerCase().replaceAll(' ', '_'),
      onTap: onTap,
      child: Row(
        children: [
          SvgPicture.asset(iconPath, colorFilter: .mode(
            color ?? Colors.grey[700]!, .srcIn,
          ),),
          const SizedBox(width: 12.0),
          Text(
            label,
            style: TextStyle(
              color: color ?? Colors.grey[800],
              fontWeight: .w500,
            ),
          ),
        ],
      ),
    );
  }

  void _showTaxDetailsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => TaxDetailsDialog(taxType: taxTypeEntity),
    );
  }

  Future<void> _showDeleteConfirmation(BuildContext context) async {
    final taxBloc = context.read<TaxBloc>();

    await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => BlocProvider.value(
        value: taxBloc,
        child: CustomDeleteDialog<TaxBloc, BaseState<dynamic>>(
          itemName: taxTypeEntity.name_en,
          title: 'deleteTax'.tr(),
          message: 'deleteHint'.tr(),
          onDelete: () {
            taxBloc.add(
              DeleteTaxTypeEvent(
                id: taxTypeEntity.id,
                restaurantId: restaurantId,
              ),
            );
          },
          isLoadingCheck: (state) => state.isLoading,
          isSuccessCheck: (state) => state.isSuccess,
          successMessageExtractor: (state) => state.message,
        ),
      ),
    );
  }
}