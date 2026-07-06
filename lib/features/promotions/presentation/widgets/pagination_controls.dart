import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';

class PaginationControls extends StatelessWidget {
  final int currentPage;
  final int totalItems;
  final bool hasReachedMax;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const PaginationControls({
    super.key,
    required this.currentPage,
    required this.totalItems,
    required this.hasReachedMax,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final bool canGoBack = currentPage > 1;
    final bool canGoForward = !hasReachedMax;

    return Container(
      padding: const .symmetric(
        horizontal: 24.0,
        vertical: 16.0,
      ),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Color(0xFFE5E5EA),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: .spaceBetween,
        children: [
          // Items info
          Text(
            '${'showing'.tr()} ${totalItems > 0 ? ((currentPage - 1) * 10 + 1) : 0} ${'to'.tr()} ${(currentPage - 1) * 10 + totalItems} ${'ofCampaigns'.tr()}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          // Navigation buttons
          Row(
            children: [
              // Previous button
              _buildNavigationButton(
                context,
                label: 'previous'.tr(),
                icon: Icons.chevron_left,
                onTap: canGoBack ? onPrevious : null,
                isEnabled: canGoBack,
              ),
              const SizedBox(width: 8.0),
              // Current page indicator
              Container(
                padding: const .symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: .circular(6),
                ),
                child: Text(
                  '$currentPage',
                  style: const TextStyle(
                    fontSize: 14.0,
                    fontWeight: .w600,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8.0),
              // Next button
              _buildNavigationButton(
                context,
                label: 'next'.tr(),
                icon: Icons.chevron_right,
                onTap: canGoForward ? onNext : null,
                isEnabled: canGoForward,
                iconOnRight: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButton(BuildContext context, {
    required String label,
    required IconData icon,
    required VoidCallback? onTap,
    required bool isEnabled,
    bool iconOnRight = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: .circular(6.0),
      child: Container(
        padding: const .symmetric(
          horizontal: 16.0,
          vertical: 8.0,
        ),
        decoration: BoxDecoration(
          color: isEnabled ? Colors.white : Colors.grey[100],
          borderRadius: .circular(6.0),
        ),
        child: Row(
          mainAxisSize: .min,
          children: iconOnRight
              ? [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: isEnabled ? Colors.black87 : Colors.grey[400],
              ),
            ),
            const SizedBox(width: 4.0),
            Icon(
              icon,
              size: 18,
              color: isEnabled ? Colors.black87 : Colors.grey[400],
            ),
          ] : [
            Icon(
              icon,
              size: 18.0,
              color: isEnabled ? Colors.black87 : Colors.grey[400],
            ),
            const SizedBox(width: 4.0),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: isEnabled ? Colors.black87 : Colors.grey[400],
              ),
            ),
          ],
        ),
      ),
    );
  }
}