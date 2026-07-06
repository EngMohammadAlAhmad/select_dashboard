import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/features/orders/domain/entities/order_entity.dart';
import 'package:select_dashboard/features/orders/presentation/widgets/confirm_status_widget.dart';
import 'package:select_dashboard/features/orders/presentation/widgets/payment_badge_widget.dart';

typedef OnStatusUpdateCallback = void Function(OrderEntity order, String newStatus);

class OrderListCardWidget extends StatefulWidget {
  final OrderEntity order;
  final OnStatusUpdateCallback? onStatusUpdate;

  const OrderListCardWidget({
    super.key,
    required this.order,
    this.onStatusUpdate,
  });

  @override
  State<OrderListCardWidget> createState() => _OrderListCardWidgetState();
}

class _OrderListCardWidgetState extends State<OrderListCardWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const .only(bottom: 12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadius.medium,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 4.0,
            offset: const Offset(0.0, 1.0),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildMainRow(),
          if (_isExpanded) _buildExpandedContent(),
        ],
      ),
    );
  }

  Widget _buildMainRow() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWideEnough = constraints.maxWidth > 600; // threshold as needed

        return InkWell(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          borderRadius: AppRadius.medium,
          child: Padding(
            padding: const .all(16.0),
            child: Row(
              crossAxisAlignment: .center,
              children: [
                // Table column
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        widget.order.table.tableNumber,
                        style: Theme.of(context).textTheme.titleLarge!.copyWith(
                          fontWeight: .normal,
                          color: AppColors.secondary,
                        ),
                        overflow: .ellipsis,
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        '#${widget.order.id}',
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          color: AppColors.grey,
                        ),
                        overflow: .ellipsis,
                      ),
                    ],
                  ),
                ),

                // Status column
                Expanded(
                  flex: 2,
                  child: Row(
                    mainAxisSize: .min,
                    children: [
                      _buildStatusBadge(),
                    ],
                  ),
                ),

                // Items column (conditionally rendered)
                if (isWideEnough)
                  Expanded(
                    flex: 3,
                    child: Text(
                      _isExpanded
                          ? 'clickToHide'.tr()
                          : '${widget.order.orderItems.length} ${'itemsClickHint'.tr()}',
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: Colors.grey,
                      ),
                      overflow: .ellipsis,
                    ),
                  ),

                // Total column
                Expanded(
                  flex: 2,
                  child: Column(
                    mainAxisSize: .min,
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        '${'syp'.tr()} ${_formatPrice(widget.order.totalAmount)}',
                        style: Theme.of(context).textTheme.titleMedium!.copyWith(
                          fontWeight: .normal,
                          color: AppColors.secondary,
                        ),
                        overflow: .ellipsis,
                      ),
                      PaymentBadgeWidget(
                        isPaid: widget.order.isPaid,
                        paymentMethod: widget.order.paymentMethod,
                      ),
                    ],
                  ),
                ),

                // Action column
                Expanded(
                  flex: 2,
                  child: Row(
                    mainAxisAlignment: .end,
                    mainAxisSize: .min,
                    children: [
                      Flexible(child: _buildActionButton()),
                      const SizedBox(width: 8.0),
                      Icon(
                        _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        color: Colors.grey.shade400,
                        size: 20.0,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusBadge() {
    final statusConfig = _getStatusConfig(widget.order.status);

    return Container(
      padding: const .symmetric(horizontal: 12.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: statusConfig.backgroundColor,
        borderRadius: AppRadius.large,
        border: .all(
          color: statusConfig.textColor,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          Container(
            width: 6.0,
            height: 6.0,
            decoration: BoxDecoration(
              color: statusConfig.dotColor,
              shape: .circle,
            ),
          ),
          const SizedBox(width: 6.0),
          Flexible(
            child: Text(
              statusConfig.label,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: statusConfig.textColor,
              ),
              overflow: .ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton() {
    final config = _getStatusActionConfig(widget.order.status);
    if (config == null) return const SizedBox.shrink();

    return SizedBox(
      height: 36.0,
      child: config.isOutlined
          ? OutlinedButton(
        onPressed: _handleStatusAction,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: config.buttonColor, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.small,
          ),
          padding: const .symmetric(horizontal: 8.0),
          minimumSize: .zero,
          tapTargetSize: .shrinkWrap,
        ),
        child: FittedBox(
          fit: .scaleDown,
          child: Text(
            config.buttonText,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              color: config.buttonColor,
              fontWeight: .bold,
            ),
          ),
        ),
      )
          : ElevatedButton(
        onPressed: _handleStatusAction,
        style: ElevatedButton.styleFrom(
          backgroundColor: config.buttonColor,
          elevation: 0.0,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.small,
          ),
          padding: const .symmetric(horizontal: 8.0),
          minimumSize: .zero,
          tapTargetSize: .shrinkWrap,
        ),
        child: FittedBox(
          fit: .scaleDown,
          child: Text(
            config.buttonText,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              color: Colors.white,
              fontWeight: .bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpandedContent() {
    return Container(
      padding: const .all(20.0),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: const .only(
          bottomLeft: .circular(12.0),
          bottomRight: .circular(12.0),
        ),
      ),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          const Divider(height: 1.0),
          const SizedBox(height: 10.0),
          ...widget.order.orderItems.map((item) => _buildOrderItem(item)),
        ],
      ),
    );
  }

  Widget _buildOrderItem(dynamic item) {
    final itemName = item.name ?? 'item'.tr();
    final quantity = item.quantity ?? 1;
    final modifiers = item.modifiers ?? [];

    return Padding(
      padding: const .only(bottom: 10.0),
      child: Row(
        crossAxisAlignment: .start,
        children: [
          Text(
            '${quantity}x',
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              color: AppColors.secondary,
              fontWeight: .bold,
            ),
          ),
          const SizedBox(width: 5.0),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  itemName,
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: AppColors.secondary,
                    fontWeight: .bold,
                  ),
                  overflow: .ellipsis,
                ),
                if (modifiers.isNotEmpty)
                  Padding(
                    padding: const .only(top: 4.0),
                    child: Column(
                      crossAxisAlignment: .start,
                      children: modifiers.map<Widget>((modifier) {
                        return Padding(
                          padding: const .only(bottom: 2.0),
                          child: Text(
                            '> ${modifier.name}',
                            style: Theme.of(context).textTheme.bodySmall,
                            overflow: .ellipsis,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleStatusAction() async {
    final order = widget.order;
    final config = _getStatusActionConfig(order.status);
    if (config == null) return;

    final confirmed = await ConfirmStatusChangeDialog.show(
      context: context,
      orderTitle: order.id.toString(),
      currentStatus: order.status,
      newStatus: config.newStatus,
      confirmButtonText: config.buttonText,
    );

    if (confirmed == true && widget.onStatusUpdate != null) {
      widget.onStatusUpdate!(order, config.newStatus);
    }
  }

  StatusActionConfig? _getStatusActionConfig(String? status) {
    switch (status) {
      case 'submitted':
        return StatusActionConfig(
          buttonText: 'prepare'.tr(),
          newStatus: 'preparing',
          requiresConfirmation: true,
        );
      case 'preparing':
        return StatusActionConfig(
          buttonText: 'markAsServed'.tr(),
          newStatus: 'ready',
          requiresConfirmation: true,
          isOutlined: true,
        );
      case 'ready':
        return StatusActionConfig(
          buttonText: 'serve'.tr(),
          newStatus: 'completed',
          requiresConfirmation: false,
        );
      default:
        return null;
    }
  }

  StatusConfig _getStatusConfig(String? status) {
    switch (status) {
      case 'submitted':
        return StatusConfig(
          label: 'sent'.tr(),
          dotColor: AppColors.secondary,
          textColor: AppColors.secondary,
          backgroundColor: Color(0xFFEDE9F8),
        );
      case 'preparing':
        return StatusConfig(
          label: 'preparing'.tr(),
          dotColor: AppColors.primary,
          textColor: AppColors.primary,
          backgroundColor: Color(0xFFFFE8E0),
        );
      case 'ready':
        return StatusConfig(
          label: 'ready'.tr(),
          dotColor: Color(0xFF00C896),
          textColor: Color(0xFF00C896),
          backgroundColor: Color(0xFFD4F7ED),
        );
      default:
        return StatusConfig(
          label: status!,
          dotColor: Colors.grey,
          textColor: Colors.grey,
          backgroundColor: Color(0xFFF5F5F5),
        );
    }
  }

  String _formatPrice(dynamic price) {
    if (price == null) return '0';
    final numericPrice = price is String ? double.tryParse(price) ?? 0 : price;
    return numericPrice.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    );
  }
}

// Helper config classes
class StatusActionConfig {
  final String buttonText;
  final String newStatus;
  final bool requiresConfirmation;
  final bool isOutlined;
  final Color buttonColor;

  const StatusActionConfig({
    required this.buttonText,
    required this.newStatus,
    this.requiresConfirmation = true,
    this.isOutlined = false,
    this.buttonColor = AppColors.primary,
  });
}

class StatusConfig {
  final String label;
  final Color dotColor;
  final Color textColor;
  final Color backgroundColor;

  const StatusConfig({
    required this.label,
    required this.dotColor,
    required this.textColor,
    required this.backgroundColor,
  });
}