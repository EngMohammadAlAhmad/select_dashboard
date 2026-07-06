import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';

class RestaurantsLoadingState extends StatelessWidget {
  const RestaurantsLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const .all(24.0),
      itemCount: 6,
      separatorBuilder: (context, index) => const SizedBox(height: 16.0),
      itemBuilder: (context, index) {
        return _ShimmerCard();
      },
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const .all(20.0),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: AppRadius.overMedium,
        border: .all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        children: [
          // Header with logo, title and status
          Row(
            children: [
              Container(
                width: 60.0,
                height: 60.0,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                  borderRadius: AppRadius.medium,
                ),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 16.0,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                        borderRadius: AppRadius.mini,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Container(
                      width: 100.0,
                      height: 12.0,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                        borderRadius: AppRadius.mini,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                margin: const .all(5.0),
                width: 70.0,
                height: 28.0,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                  borderRadius: AppRadius.small,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16.0),

          // Branch Code
          Container(
            width: 120.0,
            height: 32.0,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
              borderRadius: AppRadius.small,
            ),
          ),
          const SizedBox(height: 12.0),

          // Contact Info
          Container(
            width: double.infinity,
            height: 14,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
              borderRadius: AppRadius.mini,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            height: 14,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
              borderRadius: AppRadius.mini,
            ),
          ),
          const SizedBox(height: 12),

          // Address
          Container(
            width: double.infinity,
            height: 14,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
              borderRadius: AppRadius.mini,
            ),
          ),
          const SizedBox(height: 12),

          // Opening Hours
          Container(
            width: 180.0,
            height: 14.0,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
              borderRadius: AppRadius.mini,
            ),
          ),
          const SizedBox(height: 16),

          // Footer with currency and actions
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              Container(
                width: 60.0,
                height: 28.0,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                  borderRadius: AppRadius.small,
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 36.0,
                    height: 36.0,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                      borderRadius: AppRadius.small,
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Container(
                    width: 36.0,
                    height: 36.0,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                      borderRadius: AppRadius.small,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}