import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/features/promotions/domain/entities/promotion_entity.dart';
import 'package:select_dashboard/features/promotions/presentation/widgets/promotion_row.dart';

class PromotionsTable extends StatelessWidget {
  final List<PromotionEntity> promotions;
  final bool isLoading;
  final int restaurantId;

  const PromotionsTable({
    super.key,
    required this.promotions,
    this.isLoading = false,
    required this.restaurantId,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            // Table Header
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;

                // Determine which headers to show based on width
                final showRedemptions = width > 1200;
                final showDuration = width > 1000;
                final showActions = width > 800;
                final showTargets = width > 600;

                return Container(
                  padding: const .symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: Color(0xFFE5E5EA),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      _buildHeaderCell(context, 'campaignName'.tr(), flex: showTargets ? 3 : 4),
                      _buildHeaderCell(context, 'type'.tr(), flex: 2),
                      if (showDuration)
                        _buildHeaderCell(context, 'duration'.tr(), flex: 2),
                      if (showTargets)
                        _buildHeaderCell(context, 'targets'.tr(), flex: 2),
                      if (showRedemptions)
                        _buildHeaderCell(context, 'duration'.tr(), flex: 2),
                      _buildHeaderCell(context, 'statusCapital'.tr(), flex: 2),
                      if (showActions)
                        _buildHeaderCell(context, 'actions'.tr(), flex: 2)
                      else
                        const SizedBox(width: 48.0), // Space for overflow menu
                    ],
                  ),
                );
              },
            ),
            // Table Rows
            Expanded(
              child: ListView.builder(
                itemCount: promotions.length,
                itemBuilder: (context, index) {
                  return PromotionRow(
                    promotion: promotions[index],
                    index: index,
                    restaurantId: restaurantId,
                  );
                },
              ),
            ),
          ],
        ),
        if (isLoading)
          Container(
            color: Colors.white.withValues(alpha: 0.7),
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
      ],
    );
  }

  Widget _buildHeaderCell(BuildContext context, String title, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        title,
        style: Theme.of(context).textTheme.bodySmall!.copyWith(
          fontWeight: .bold,
          color: Colors.grey,
        ),
      ),
    );
  }
}