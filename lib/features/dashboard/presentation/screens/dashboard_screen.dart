import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_text_styles.dart';
import 'package:select_dashboard/core/widgets/app_card.dart';
import 'package:select_dashboard/features/dashboard/presentation/activity_item_widget.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const .all(24.0),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            // Page Header
            Text(
              'dashboard'.tr(),
              style: AppTextStyles.heading1(context),
            ),
            const SizedBox(height: 8.0),
            Text(
              'welcomeBack2'.tr(),
              style: AppTextStyles.textSecondary(context),
            ),
            const SizedBox(height: 32.0),

            // Stats Cards Row with Brilliant Hover Effects
            Row(
              children: [
                Expanded(
                  child: AppStatCard(
                    title: 'Total Revenue',
                    value: '\$45,231',
                    icon: Icons.attach_money,
                    subtitle: '+20.1% from last month',
                    iconColor: const Color(0xFF10B981),
                    onTap: () => print('Revenue tapped'),
                  ),
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: AppStatCard(
                    title: 'Active Users',
                    value: '2,345',
                    icon: Icons.people,
                    subtitle: '+12.5% from last month',
                    iconColor: const Color(0xFF3B82F6),
                    onTap: () => print('Users tapped'),
                  ),
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: AppStatCard(
                    title: 'Orders',
                    value: '156',
                    icon: Icons.shopping_bag,
                    subtitle: '-3.2% from last month',
                    iconColor: const Color(0xFFF59E0B),
                    onTap: () => print('Orders tapped'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32.0),

            // Section Header with Action Buttons
            Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                Text(
                  'Recent Activity',
                  style: AppTextStyles.heading2(context),
                ),
              ],
            ),
            const SizedBox(height: 16.0),

            // Activity Cards with Hover Animation
            Row(
              crossAxisAlignment: .start,
              children: [
                Expanded(
                  flex: 2,
                  child: AppInfoCard(
                    title: 'Latest Orders',
                    icon: Icons.receipt_long,
                    trailing: IconButton(
                      icon: const Icon(Icons.more_vert),
                      onPressed: () {},
                    ),
                    content: Column(
                      children: [
                        ActivityItem(
                          title: 'Order #1234',
                          subtitle: 'John Doe - 2 items',
                          time: '5 mins ago',
                          icon: Icons.shopping_cart,
                        ),
                        const Divider(height: 24.0),
                        ActivityItem(
                          title: 'Order #1235',
                          subtitle: 'Jane Smith - 1 item',
                          time: '12 mins ago',
                          icon: Icons.shopping_cart,
                        ),
                        const Divider(height: 24.0),
                        ActivityItem(
                          title: 'Order #1236',
                          subtitle: 'Bob Johnson - 5 items',
                          time: '25 mins ago',
                          icon: Icons.shopping_cart,
                        ),
                      ],
                    ),
                    onTap: () => print('Orders card tapped'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
