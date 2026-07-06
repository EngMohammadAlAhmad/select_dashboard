import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';

class RestaurantHeaderWidget extends StatelessWidget {
  final RestaurantEntity restaurant;

  const RestaurantHeaderWidget({
    super.key,
    required this.restaurant,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const .all(16.0),
      padding: const .all(16.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: AppRadius.overMedium,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
            blurRadius: 12.0,
            offset: const Offset(0.0, 4.0),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const .all(12.0),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: AppRadius.medium,
            ),
            child: const Icon(
              Icons.restaurant,
              color: Colors.white,
              size: 28.0,
            ),
          ),
          const SizedBox(width: 16.0),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  context.locale.languageCode == 'en'
                      ? restaurant.name_en
                      : restaurant.name_ar,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: .bold,
                  ),
                ),
                const SizedBox(height: 4.0),
                Row(
                  children: [
                    const Icon(
                      Icons.soup_kitchen,
                      color: Colors.white70,
                      size: 14.0,
                    ),
                    const SizedBox(width: 4.0),
                    Text(
                      context.locale.languageCode == 'en'
                          ? restaurant.name_ar
                          : restaurant.name_en,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class SliverViewSwitcher extends StatelessWidget {
  final String selectedView;
  final ValueChanged<String> onViewChanged;

  const SliverViewSwitcher({
    super.key,
    required this.selectedView,
    required this.onViewChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SliverPersistentHeader(
      pinned: false,
      delegate: _ViewSwitcherDelegate(
        selectedView: selectedView,
        onViewChanged: onViewChanged,
      ),
    );
  }
}

class _ViewSwitcherDelegate extends SliverPersistentHeaderDelegate {
  final String selectedView;
  final ValueChanged<String> onViewChanged;

  _ViewSwitcherDelegate({
    required this.selectedView,
    required this.onViewChanged,
  });

  @override
  double get minExtent => 64;

  @override
  double get maxExtent => 64;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      padding: const .all(8.0),
      margin: const .symmetric(horizontal: 10.0),
      decoration: BoxDecoration(
        borderRadius: AppRadius.large,
        color: Theme.of(context).colorScheme.surface,
      ),
      child: Row(
        spacing: 8.0,
        children: [
          _buildButton(context, 'Restaurant'),
          _buildButton(context, 'Main Hall'),
          _buildButton(context, 'Terrace'),
          _buildButton(context, 'VIP Lounge'),
        ],
      ),
    );
  }

  Widget _buildButton(BuildContext context, String view) {
    final isSelected = selectedView == view;

    return Expanded(
      child: InkWell(
        borderRadius: AppRadius.medium,
        onTap: () => onViewChanged(view),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const .symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? Theme.of(context).colorScheme.secondary
                : Colors.transparent,
            borderRadius: AppRadius.large,
          ),
          alignment: Alignment.center,
          child: Text(
            view,
            style: TextStyle(
              fontWeight: .w600,
              color: isSelected
                  ? Colors.white
                  : Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _ViewSwitcherDelegate oldDelegate) {
    return oldDelegate.selectedView != selectedView;
  }
}
