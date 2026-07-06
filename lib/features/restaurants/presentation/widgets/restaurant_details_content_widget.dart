import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';
import 'package:select_dashboard/features/restaurants/presentation/widgets/info_card_widget.dart';
import 'package:select_dashboard/features/restaurants/presentation/widgets/info_row_widget.dart';

class RestaurantDetailsContent extends StatelessWidget {
  final RestaurantEntity restaurant;
  final bool isDark;
  final void Function(String url) onOpenUrl;
  final void Function(String phone) onCallPhone;
  final void Function(String email) onSendEmail;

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
    return Padding(
      padding: const .all(24.0),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          // Basic Information Card
          InfoCard(
            title: 'basicInformation'.tr(),
            titleIcon: Icons.info_outline,
            children: [
              InfoRow(
                icon: Icons.badge_outlined,
                label: 'branchCode'.tr(),
                value: restaurant.branchCode,
                isDark: isDark,
              ),
              InfoRow(
                icon: Icons.account_tree_outlined,
                label: 'parentID'.tr(),
                value: restaurant.parentId?.toString() ?? 'N/A',
                isDark: isDark,
              ),
              InfoRow(
                icon: Icons.language,
                label: 'timezone'.tr(),
                value: restaurant.timeZone!,
                isDark: isDark,
              ),
              InfoRow(
                icon: Icons.attach_money,
                label: 'currency'.tr(),
                value: restaurant.currency!,
                isDark: isDark,
              ),
            ],
          ),

          const SizedBox(height: 20.0),

          // Contact Information Card
          InfoCard(
            title: 'contactInformation'.tr(),
            titleIcon: Icons.contact_phone_outlined,
            children: [
              InfoRow(
                icon: Icons.phone_outlined,
                label: 'phone'.tr(),
                value: restaurant.phone,
                isDark: isDark,
                isCopyable: true,
                isClickable: true,
                onTap: () => onCallPhone(restaurant.phone),
              ),
              InfoRow(
                icon: Icons.email_outlined,
                label: 'email'.tr(),
                value: restaurant.email,
                isDark: isDark,
                isCopyable: true,
                isClickable: true,
                onTap: () => onSendEmail(restaurant.email),
              ),
              InfoRow(
                icon: Icons.location_on_outlined,
                label: 'address'.tr(),
                value: restaurant.address!,
                isDark: isDark,
                isCopyable: true,
              ),
            ],
          ),

          const SizedBox(height: 20.0),

          // Operating Hours Card
          InfoCard(
            title: 'operatingHours'.tr(),
            titleIcon: Icons.access_time_outlined,
            children: [
              InfoRow(
                icon: Icons.schedule_outlined,
                label: 'hours'.tr(),
                value: restaurant.openingHours!,
                isDark: isDark,
              ),
            ],
          ),

          const SizedBox(height: 20.0),

          // Location & Resources Card
          InfoCard(
            title: 'locationAndResources'.tr(),
            titleIcon: Icons.map_outlined,
            children: [
              InfoRow(
                icon: Icons.map_outlined,
                label: 'mapURL'.tr(),
                value: restaurant.locationMapUrl!,
                isDark: isDark,
                isClickable: true,
                onTap: () => onOpenUrl(restaurant.locationMapUrl!),
              ),
              InfoRow(
                icon: Icons.image_outlined,
                label: 'logoURL'.tr(),
                value: restaurant.logoUrl!,
                isDark: isDark,
                isClickable: true,
                onTap: () => onOpenUrl(restaurant.logoUrl!),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
