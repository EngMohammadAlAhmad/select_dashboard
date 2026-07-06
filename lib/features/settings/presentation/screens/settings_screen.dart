import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/themes/app_text_styles.dart';
import 'package:select_dashboard/features/theme/domain/entities/theme_entity.dart';
import 'package:select_dashboard/features/theme/presentation/blocs/theme_bloc.dart';
import 'package:select_dashboard/features/language/presentation/widgets/language_selector.dart';
import 'package:select_dashboard/features/settings/presentation/widgets/change_password_dialog.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text('settings'.tr()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Appearance Section
            _buildSectionTitle(context, 'appearance'.tr(), Icons.palette_outlined),
            const SizedBox(height: 12.0),
            _buildThemeCard(context, isDark),

            const SizedBox(height: 32.0),

            // Localization Section
            _buildSectionTitle(context, 'localization'.tr(), Icons.language_outlined),
            const SizedBox(height: 12.0),
            _buildLanguageCard(context, isDark),

            const SizedBox(height: 32.0),

            // Account Section
            _buildSectionTitle(context, 'account'.tr(), Icons.person_outline),
            const SizedBox(height: 12.0),
            _buildAccountCard(context, isDark),

            const SizedBox(height: 32.0),

            // About Section
            _buildSectionTitle(context, 'about'.tr(), Icons.info_outline),
            const SizedBox(height: 12.0),
            _buildAboutCard(context, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20.0,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 8.0),
        Text(
          title,
          style: AppTextStyles.heading3(context).copyWith(fontSize: 18.0),
        ),
      ],
    );
  }

  Widget _buildThemeCard(BuildContext context, bool isDark) {
    return BlocBuilder<ThemeBloc, BaseState<ThemeEntity>>(
      builder: (context, state) {
        final isLightMode = state.data?.themeType == ThemeType.light;

        return Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            borderRadius: AppRadius.overMedium,
            border: Border.all(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              width: 1.0,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12.0),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: AppRadius.medium,
                  ),
                  child: Icon(
                    isLightMode ? Icons.light_mode : Icons.dark_mode,
                    color: Theme.of(context).colorScheme.primary,
                    size: 24.0,
                  ),
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'theme'.tr(),
                        style: AppTextStyles.bodyLarge(context).copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        isLightMode
                            ? 'light'.tr()
                            : 'dark'.tr(),
                        style: AppTextStyles.textSecondary(context),
                      ),
                    ],
                  ),
                ),
                _buildCustomSwitch(context, !isLightMode, (value) {
                  //context.read<ThemeBloc>().add(ToggleThemeEvent());
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCustomSwitch(BuildContext context, bool value, ValueChanged<bool> onChanged) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        width: 56.0,
        height: 32.0,
        decoration: BoxDecoration(
          borderRadius: AppRadius.overMedium,
          color: value
              ? Theme.of(context).colorScheme.primary
              : (Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF334155)
              : const Color(0xFFE2E8F0)),
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              left: value ? 26.0 : 2.0,
              top: 2.0,
              child: Container(
                width: 28.0,
                height: 28.0,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 4.0,
                      offset: const Offset(0.0, 2.0),
                    ),
                  ],
                ),
                child: Icon(
                  value ? Icons.dark_mode : Icons.light_mode,
                  size: 16.0,
                  color: value
                      ? Theme.of(context).colorScheme.primary
                      : const Color(0xFF64748B),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageCard(BuildContext context, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: AppRadius.overMedium,
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          width: 1.0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12.0),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: AppRadius.medium,
                  ),
                  child: Icon(
                    Icons.translate,
                    color: Theme.of(context).colorScheme.primary,
                    size: 24.0,
                  ),
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'language'.tr(),
                        style: AppTextStyles.bodyLarge(context).copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        'languageHint'.tr(),
                        style: AppTextStyles.textSecondary(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20.0),
            const LanguageSelector(),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountCard(BuildContext context, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: AppRadius.overMedium,
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          width: 1.0,
        ),
      ),
      child: Column(
        children: [
          _buildSettingItem(
            context,
            'profile'.tr(),
            'profileHint'.tr(),
            Icons.person_outline,
            isDark,
                () {
              // TODO: Navigate to profile
            },
          ),
          _buildDivider(isDark),
          _buildSettingItem(
            context,
            'security'.tr(),
            'securityHint'.tr(),
            Icons.lock_outline,
            isDark,
                () {
              // Show change password dialog
              showDialog(
                context: context,
                builder: (context) => const ChangePasswordDialog(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAboutCard(BuildContext context, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: AppRadius.overMedium,
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          width: 1.0,
        ),
      ),
      child: Column(
        children: [
          _buildSettingItem(
            context,
            'version'.tr(),
            '1.0.0',
            Icons.info_outline,
            isDark,
            null,
            showArrow: false,
          ),
          _buildDivider(isDark),
          _buildSettingItem(
            context,
            'terms'.tr(),
            'termsHint'.tr(),
            Icons.description_outlined,
            isDark,
                () {
              // TODO: Open terms
            },
          ),
          _buildDivider(isDark),
          _buildSettingItem(
            context,
            'privacy'.tr(),
            'privacyHint'.tr(),
            Icons.privacy_tip_outlined,
            isDark,
                () {
              // TODO: Open privacy policy
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem(
      BuildContext context,
      String title,
      String subtitle,
      IconData icon,
      bool isDark,
      VoidCallback? onTap, {
        bool showArrow = true,
      }) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.overMedium,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                borderRadius: AppRadius.ordinary,
              ),
              child: Icon(
                icon,
                size: 20.0,
                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              ),
            ),
            const SizedBox(width: 16.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.bodyMedium(context).copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    subtitle,
                    style: AppTextStyles.textSecondary(context).copyWith(
                      fontSize: 13.0,
                    ),
                  ),
                ],
              ),
            ),
            if (showArrow)
              Icon(
                Icons.arrow_forward_ios,
                size: 16.0,
                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Divider(
        height: 1.0,
        thickness: 1.0,
        color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
      ),
    );
  }
}