import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/features/orders/domain/entities/order_entity.dart';
import 'package:select_dashboard/features/orders/presentation/widgets/confirm_status_widget.dart';
import 'package:select_dashboard/features/orders/presentation/widgets/order_list_card_widget.dart';
import 'package:select_dashboard/features/orders/presentation/widgets/payment_badge_widget.dart';

typedef OnStatusUpdateCallback = void Function(OrderEntity order, String newStatus);

class OrderCardWidget extends StatefulWidget {
  final OrderEntity order;
  final Color statusColor;
  final OnStatusUpdateCallback? onStatusUpdate;

  const OrderCardWidget({
    super.key,
    required this.order,
    required this.statusColor,
    this.onStatusUpdate,
  });

  @override
  State<OrderCardWidget> createState() => _OrderCardWidgetState();
}

class _OrderCardWidgetState extends State<OrderCardWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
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
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        children: [
          _buildHeader(),
          _buildItemsSummary(),
          if (_isExpanded) _buildExpandedContent(),
          _buildFooter(),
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
          buttonText: 'markAsReady'.tr(),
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

  Widget _buildHeader() {
    return Padding(
      padding: const .all(16.0),
      child: Row(
        mainAxisAlignment: .spaceBetween,
        children: [
          Flexible(
            child: Text(
              widget.order.table.tableNumber,
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                fontWeight: .normal,
                color: AppColors.secondary,
              ),
              overflow: .ellipsis,
            ),
          ),
          Flexible(
            child: Text(
              '#${widget.order.id}',
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: AppColors.grey,
              ),
              overflow: .ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsSummary() {
    final itemCount = widget.order.orderItems.length;
    final summaryText = _isExpanded ? 'hide'.tr() : 'clickToView'.tr();

    return InkWell(
      onTap: () => setState(() => _isExpanded = !_isExpanded),
      child: Padding(
        padding: const .symmetric(horizontal: 16.0),
        child: Row(
          mainAxisAlignment: .spaceBetween,
          children: [
            Flexible(
              child: Text(
                '$itemCount ${itemCount == 1 ? 'item'.tr() : 'items'.tr()} — $summaryText',
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: Colors.grey,
                ),
                overflow: .ellipsis,
              ),
            ),
            Icon(
              _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              color: Colors.grey.shade600,
              size: 20.0,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandedContent() {
    return Padding(
      padding: const .symmetric(horizontal: 16.0, vertical: 5.0),
      child: Column(
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        children: [
          const Divider(height: 1.0),
          const SizedBox(height: 5.0),
          ...widget.order.orderItems.map((item) => _buildOrderItem(item)),
          const SizedBox(height: 5.0),
          PaymentBadgeWidget(
            isPaid: widget.order.isPaid,
            paymentMethod: widget.order.paymentMethod,
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(dynamic item) {
    final itemName = item.name ?? 'item'.tr();
    final quantity = item.quantity ?? 1;
    final modifiers = item.modifiers ?? [];

    return Padding(
      padding: const .only(bottom: 5.0),
      child: Column(
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        children: [
          Row(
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
                child: Text(
                  itemName,
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: AppColors.secondary,
                    fontWeight: .bold,
                  ),
                  overflow: .ellipsis,
                ),
              ),
            ],
          ),
          if (modifiers.isNotEmpty)
            Padding(
              padding: const .only(left: 24.0, top: 4.0),
              child: Column(
                crossAxisAlignment: .start,
                mainAxisSize: .min,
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
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const .all(16.0),
      child: Column(
        mainAxisSize: .min,
        children: [
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Text(
                'total'.tr(),
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  fontWeight: .normal,
                  color: AppColors.secondary,
                ),
              ),
              Text(
                '${'syp'.tr()} ${_formatPrice(widget.order.totalAmount)}',
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  fontWeight: .normal,
                  color: AppColors.secondary,
                ),
                overflow: .ellipsis,
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          _buildActionButton(),
        ],
      ),
    );
  }

  Widget _buildActionButton() {
    final config = _getStatusActionConfig(widget.order.status);
    if (config == null) return const SizedBox.shrink();

    return SizedBox(
      height: 40.0,
      width: double.infinity,
      child: config.isOutlined
          ? OutlinedButton(
        onPressed: _handleStatusAction,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: config.buttonColor, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.medium,
          ),
          padding: const .symmetric(horizontal: 12.0),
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
            borderRadius: AppRadius.medium,
          ),
          padding: const .symmetric(horizontal: 12.0),
          minimumSize: .zero,
          tapTargetSize: .shrinkWrap,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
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

  String _formatPrice(dynamic price) {
    if (price == null) return '0';
    final numericPrice = price is String ? double.tryParse(price) ?? 0 : price;
    return numericPrice.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    );
  }
}
