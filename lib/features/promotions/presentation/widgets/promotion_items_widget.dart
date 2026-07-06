import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/error_widget.dart';
import 'package:select_dashboard/features/promotions/domain/entities/promotion_item_entity.dart';
import 'package:select_dashboard/features/promotions/presentation/blocs/promotion_items_bloc/promotion_items_bloc.dart';

class PromotionItemsDialog extends StatefulWidget {
  final int promotionId;
  final String promotionName;

  const PromotionItemsDialog({
    super.key,
    required this.promotionId,
    required this.promotionName,
  });

  @override
  State<PromotionItemsDialog> createState() => _PromotionItemsDialogState();
}

class _PromotionItemsDialogState extends State<PromotionItemsDialog> {
  @override
  void initState() {
    super.initState();
    // Fetch items when dialog opens
    context.read<PromotionItemsBloc>().add(
      GetPromotionItemsEvent(promotionId: widget.promotionId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: .circular(16.0),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.5,
        constraints: const BoxConstraints(maxHeight: 600),
        padding: const .all(24.0),
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 20.0),
            Expanded(
              child: BlocBuilder<PromotionItemsBloc, BaseState<dynamic>>(
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (state.isError) {
                    return GeneralErrorWidget(
                      message: state.message ?? 'failedToLoadItems'.tr(),
                    );
                  }

                  if (state.isSuccess && state.data is List<PromotionItemEntity>) {
                    final items = state.data as List<PromotionItemEntity>;

                    if (items.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: .center,
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              size: 48.0,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16.0),
                            Text(
                              'noItemsLinked'.tr(),
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      itemCount: items.length,
                      separatorBuilder: (context, index) => const Divider(height: 1.0),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return _buildItemTile(context, item, index);
                      },
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
            const SizedBox(height: 20.0),
            _buildFooter(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(
                'linkedItems'.tr(),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: .bold,
                ),
              ),
              const SizedBox(height: 4.0),
              Text(
                widget.promotionName,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
          padding: .zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  Widget _buildItemTile(BuildContext context, PromotionItemEntity item, int index) {
    return Container(
      padding: const .symmetric(vertical: 12.0, horizontal: 8.0),
      child: Row(
        children: [
          Container(
            width: 40.0,
            height: 40.0,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: .circular(8.0),
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: .bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16.0),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  item.menuItem.nameEn,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: .w600,
                  ),
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
                if (item.menuItem.nameAr.isNotEmpty) ...[
                  const SizedBox(height: 4.0),
                  Text(
                    item.menuItem.nameAr,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: .ellipsis,
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const .symmetric(horizontal: 12.0, vertical: 6.0),
            decoration: BoxDecoration(
              color: AppColors.blueAccent,
              borderRadius: AppRadius.overMedium,
            ),
            child: Text(
              'ID: ${item.menuItemId}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.blue2,
                fontWeight: .w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Row(
      mainAxisAlignment: .end,
      children: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('close'.tr()),
        ),
      ],
    );
  }
}