import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';

class RestaurantDetailsContent extends StatelessWidget {
  final RestaurantEntity restaurant;
  final bool isDark;
  final Function(String) onOpenUrl;
  final Function(String) onCallPhone;
  final Function(String) onSendEmail;

  const RestaurantDetailsContent({
    super.key,
    required this.restaurant,
    required this.isDark,
    required this.onOpenUrl,
    required this.onCallPhone,
    required this.onSendEmail,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        // About section
        _buildSection(
          context,
          title: 'about'.tr(),
          icon: Icons.info_outline,
          child: Column(
            crossAxisAlignment: .start,
            children: [
              if (restaurant.name_en.isNotEmpty == true)
                _buildDetailItem(
                  context,
                  label: 'description'.tr(),
                  value: restaurant.name_en,
                  multiline: true,
                ),
              if (restaurant.name_ar.isNotEmpty == true)
                _buildDetailItem(
                  context,
                  label: 'arabicDescription'.tr(),
                  value: restaurant.name_ar,
                  multiline: true,
                ),
            ],
          ),
        ),

        // Contact section
        _buildSection(
          context,
          title: 'contact'.tr(),
          icon: Icons.contact_phone_outlined,
          child: Column(
            crossAxisAlignment: .start,
            children: [
              if (restaurant.phone.isNotEmpty == true)
                _buildActionItem(
                  context,
                  icon: Icons.phone_outlined,
                  label: 'phone'.tr(),
                  value: restaurant.phone,
                  onTap: () => onCallPhone(restaurant.phone),
                  actionText: 'call'.tr(),
                ),
              if (restaurant.email.isNotEmpty == true)
                _buildActionItem(
                  context,
                  icon: Icons.email_outlined,
                  label: 'email'.tr(),
                  value: restaurant.email,
                  onTap: () => onSendEmail(restaurant.email),
                  actionText: 'sendEmail'.tr(),
                ),
              if (restaurant.locationMapUrl!.isNotEmpty)
                _buildActionItem(
                  context,
                  icon: Icons.language_outlined,
                  label: 'website'.tr(),
                  value: restaurant.locationMapUrl!,
                  onTap: () => onOpenUrl(restaurant.locationMapUrl!),
                  actionText: 'visit'.tr(),
                ),
            ],
          ),
        ),

        // Location section
        _buildSection(
          context,
          title: 'location'.tr(),
          icon: Icons.location_on_outlined,
          child: restaurant.address?.isNotEmpty == true
              ? _buildDetailItem(
            context,
            label: 'address'.tr(),
            value: restaurant.address!,
            multiline: true,
          )
              : Text(
            'noAddress'.tr(),
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSection(
      BuildContext context, {
        required String title,
        required IconData icon,
        required Widget child,
      }) {
    return Container(
      margin: const .only(bottom: 24.0),
      padding: const .all(20.0),
      decoration: BoxDecoration(
        color: isDark
            ? Theme.of(context).colorScheme.surfaceContainerHighest
            : Colors.white,
        borderRadius: AppRadius.overMedium,
        border: .all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.3),
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Row(
            children: [
              Container(
                padding: const .all(8.0),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: AppRadius.ordinary,
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: .w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildDetailItem(
      BuildContext context, {
        required String label,
        required String value,
        bool multiline = false,
      }) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: .w500,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: .w500,
            height: 1.4,
          ),
          maxLines: multiline ? null : 2,
          overflow: multiline ? null : TextOverflow.ellipsis,
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildActionItem(
      BuildContext context, {
        required IconData icon,
        required String label,
        required String value,
        required VoidCallback onTap,
        required String actionText,
      }) {
    return Container(
      margin: const .only(bottom: 12.0),
      padding: const .all(16.0),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.black.withValues(alpha: 0.05)
            : Colors.grey[50],
        borderRadius: AppRadius.medium,
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: .w500,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onTap,
            child: Text(actionText),
          ),
        ],
      ),
    );
  }
}