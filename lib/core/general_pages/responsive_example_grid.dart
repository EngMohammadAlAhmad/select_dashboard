/*
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_text_styles.dart';
import 'package:select_dashboard/core/themes/app_button_styles.dart';
import 'package:select_dashboard/core/widgets/app_card.dart';
import 'package:select_dashboard/core/utils/responsive_utils.dart';
import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';

class RestaurantCard extends StatelessWidget {
  final RestaurantEntity restaurant;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const RestaurantCard({
    super.key,
    required this.restaurant,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, screenSize) {
        // On mobile, use compact layout
        if (screenSize == ScreenSize.mobile) {
          return _buildCompactCard(context);
        }
        // On larger screens, use full layout
        return _buildFullCard(context);
      },
    );
  }

  Widget _buildFullCard(BuildContext context) {
    final isMain = restaurant.parentId == null;

    return AppCard(
      onTap: onTap,
      padding: Responsive.getPadding(
        context,
        mobile: 16,
        tablet: 18,
        desktop: 20,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Use SingleChildScrollView to prevent overflow
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    // Header with logo and status
                    Row(
                      children: [
                        _buildLogo(context),
                        SizedBox(width: Responsive.spacing(context, mobile: 12, desktop: 16)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: .start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      restaurant.name_en,
                                      style: AppTextStyles.heading4(context).copyWith(
                                        fontSize: Responsive.fontSize(
                                          context,
                                          mobile: 16,
                                          desktop: 18,
                                        ),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (isMain) _buildMainBadge(context),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                restaurant.name_ar,
                                style: AppTextStyles.textSecondary(context),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ],
                          ),
                        ),
                        _buildStatusBadge(context),
                      ],
                    ),
                    SizedBox(height: Responsive.spacing(context, mobile: 12, desktop: 16)),

                    // Branch Code
                    _buildInfoChip(
                      context,
                      icon: Icons.qr_code,
                      label: restaurant.branchCode,
                    ),
                    SizedBox(height: Responsive.spacing(context, mobile: 10, desktop: 12)),

                    // Contact Info - Always use Column to save space
                    _buildInfoRow(
                      context,
                      icon: Icons.phone_outlined,
                      text: restaurant.phone,
                    ),
                    const SizedBox(height: 8),
                    _buildInfoRow(
                      context,
                      icon: Icons.email_outlined,
                      text: restaurant.email,
                    ),
                    SizedBox(height: Responsive.spacing(context, mobile: 10, desktop: 12)),

                    // Address
                    _buildInfoRow(
                      context,
                      icon: Icons.location_on_outlined,
                      text: restaurant.address,
                    ),
                    SizedBox(height: Responsive.spacing(context, mobile: 10, desktop: 12)),

                    // Opening Hours
                    _buildInfoRow(
                      context,
                      icon: Icons.access_time,
                      text: restaurant.openingHours,
                    ),

                    // Spacer pushes footer to bottom
                    const Spacer(),

                    // Footer with currency and actions
                    Row(
                      mainAxisAlignment: .spaceBetween,
                      children: [
                        _buildCurrencyChip(context),
                        _buildActionButtons(context),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCompactCard(BuildContext context) {
    final isMain = restaurant.parentId == null;

    return AppCard(
      onTap: onTap,
      padding: const .all(16),
      child: Column(
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        children: [
          // Compact header
          Row(
            crossAxisAlignment: .start,
            children: [
              _buildLogo(context, size: 50),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            restaurant.name_en,
                            style: AppTextStyles.heading4(context).copyWith(fontSize: 16),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isMain) ...[
                          const SizedBox(width: 4),
                          _buildMainBadge(context, compact: true),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      restaurant.name_ar,
                      style: AppTextStyles.textSecondary(context).copyWith(fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _buildStatusBadge(context, compact: true),
            ],
          ),
          const SizedBox(height: 12),

          // Compact info
          _buildInfoRow(
            context,
            icon: Icons.qr_code,
            text: restaurant.branchCode,
            compact: true,
          ),
          const SizedBox(height: 6),
          _buildInfoRow(
            context,
            icon: Icons.phone_outlined,
            text: restaurant.phone,
            compact: true,
          ),
          const SizedBox(height: 6),
          _buildInfoRow(
            context,
            icon: Icons.location_on_outlined,
            text: restaurant.address,
            compact: true,
          ),
          const SizedBox(height: 12),

          // Footer
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              _buildCurrencyChip(context, compact: true),
              _buildActionButtons(context, compact: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLogo(BuildContext context, {double? size}) {
    final logoSize = size ?? Responsive.value(
      context,
      mobile: 50.0,
      tablet: 55.0,
      desktop: 60.0,
    );

    return Container(
      width: logoSize,
      height: logoSize,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.secondary,
          ],
        ),
        borderRadius: AppRadius.medium,
      ),
      child: Icon(
        Icons.restaurant,
        color: Colors.white,
        size: logoSize! * 0.46,
      ),
    );
  }

  Widget _buildMainBadge(BuildContext context, {bool compact = false}) {
    return Container(
      padding: .symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
        borderRadius: AppRadius.tine,
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          Icon(
            Icons.star,
            size: compact ? 10 : 12,
            color: const Color(0xFFF59E0B),
          ),
          SizedBox(width: compact ? 2 : 4),
          Text(
            'MAIN',
            style: AppTextStyles.caption(context).copyWith(
              color: const Color(0xFFF59E0B),
              fontWeight: .bold,
              fontSize: compact ? 9 : 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context, {bool compact = false}) {
    return Container(
      padding: .symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: restaurant.isActive
            ? const Color(0xFF10B981).withValues(alpha: 0.15)
            : const Color(0xFFEF4444).withValues(alpha: 0.15),
        borderRadius: AppRadius.small,
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          Container(
            width: compact ? 5 : 6,
            height: compact ? 5 : 6,
            decoration: BoxDecoration(
              color: restaurant.isActive
                  ? const Color(0xFF10B981)
                  : const Color(0xFFEF4444),
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: compact ? 4 : 6),
          Text(
            restaurant.isActive ? 'Active' : 'Inactive',
            style: AppTextStyles.caption(context).copyWith(
              color: restaurant.isActive
                  ? const Color(0xFF10B981)
                  : const Color(0xFFEF4444),
              fontWeight: .w600,
              fontSize: compact ? 10 : 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(BuildContext context, {
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const .symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: AppRadius.small,
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          Icon(
            icon,
            size: 16,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              style: AppTextStyles.bodySmall(context).copyWith(
                fontWeight: .w600,
                fontFamily: 'monospace',
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
      BuildContext context, {
        required IconData icon,
        required String text,
        bool compact = false,
      }) {
    return Row(
      children: [
        Icon(
          icon,
          size: compact ? 14 : 16,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodySmall(context).copyWith(
              fontSize: compact ? 12 : null,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildCurrencyChip(BuildContext context, {bool compact = false}) {
    return Container(
      padding: .symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: AppRadius.small,
      ),
      child: Row(
        mainAxisSize: .min,
        children: [
          Icon(
            Icons.attach_money,
            size: compact ? 14 : 16,
            color: Theme.of(context).colorScheme.primary,
          ),
          SizedBox(width: compact ? 2 : 4),
          Text(
            restaurant.currency,
            style: AppTextStyles.bodySmall(context).copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: .w600,
              fontSize: compact ? 11 : 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, {bool compact = false}) {
    if (compact) {
      return Row(
        mainAxisSize: .min,
        children: [
          if (onEdit != null)
            IconButton(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined, size: 18),
              iconSize: 18,
              padding: const .all(8),
              constraints: const BoxConstraints(),
              tooltip: 'Edit',
            ),
          if (onDelete != null)
            IconButton(
              onPressed: onDelete,
              icon: Icon(
                Icons.delete_outline,
                size: 18,
                color: Theme.of(context).colorScheme.error,
              ),
              iconSize: 18,
              padding: const .all(8),
              constraints: const BoxConstraints(),
              tooltip: 'Delete',
            ),
        ],
      );
    }

    return Row(
      mainAxisSize: .min,
      children: [
        if (onEdit != null)
          IconButton(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, size: 20),
            tooltip: 'Edit',
            style: AppButtonStyles.icon(context),
          ),
        if (onDelete != null) ...[
          const SizedBox(width: 8),
          IconButton(
            onPressed: onDelete,
            icon: Icon(
              Icons.delete_outline,
              size: 20,
              color: Theme.of(context).colorScheme.error,
            ),
            tooltip: 'Delete',
            style: AppButtonStyles.icon(context),
          ),
        ],
      ],
    );
  }
}

class RestaurantsEmptyState extends StatelessWidget {
  final VoidCallback? onAddPressed;

  const RestaurantsEmptyState({super.key, this.onAddPressed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: Responsive.getPadding(context, mobile: 24, desktop: 32),
        child: Column(
          mainAxisAlignment: .center,
          children: [
            Container(
              width: Responsive.value(
                context,
                mobile: 100.0,
                tablet: 110.0,
                desktop: 120.0,
              ),
              height: Responsive.value(
                context,
                mobile: 100.0,
                tablet: 110.0,
                desktop: 120.0,
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.restaurant_menu,
                size: Responsive.value(
                  context,
                  mobile: 50.0,
                  tablet: 55.0,
                  desktop: 60.0,
                ),
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Restaurants Found',
              style: AppTextStyles.heading3(context),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first restaurant to get started',
              style: AppTextStyles.textSecondary(context),
              textAlign: TextAlign.center,
            ),
            if (onAddPressed != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onAddPressed,
                style: AppButtonStyles.primary(context),
                icon: const Icon(Icons.add, size: 20),
                label: const Text('Add Restaurant'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}*/

// and in the screen of display :
/*Widget _buildGridView(List<RestaurantEntity> restaurants) {
    return Padding(
      padding: const .all(24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final crossAxisCount = constraints.maxWidth > 1200 ? 3 : 2;

          return GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.2,
            ),
            itemCount: restaurants.length,
            itemBuilder: (context, index) {
              return RestaurantCard(
                restaurant: restaurants[index],
                onTap: () => _handleRestaurantTap(restaurants[index]),
                onEdit: () => _handleEditRestaurant(restaurants[index]),
                onDelete: () => _handleDeleteRestaurant(restaurants[index]),
              );
            },
          );
        },
      ),
    );
  }*/
