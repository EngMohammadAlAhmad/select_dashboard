import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/themes/app_text_styles.dart';
import 'package:select_dashboard/features/auth/presentation/widgets/email_textfield_widget.dart';
import 'package:select_dashboard/features/auth/presentation/widgets/login_buttons.dart';
import 'package:select_dashboard/features/auth/presentation/widgets/password_textfield_widget.dart';
import 'package:select_dashboard/features/auth/presentation/widgets/switch_custom_widget.dart';

/// Main login form card that composes all login widgets
class LoginCard extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool rememberMe;
  final bool isLoading;
  final ValueChanged<bool> onRememberChanged;
  final VoidCallback onLoginPressed;
  final VoidCallback onForgotPassword;
  final VoidCallback? onGooglePressed;
  final VoidCallback? onMicrosoftPressed;
  final VoidCallback onSignUpPressed;

  const LoginCard({
    super.key,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.rememberMe,
    required this.isLoading,
    required this.onRememberChanged,
    required this.onLoginPressed,
    required this.onForgotPassword,
    required this.onSignUpPressed,
    this.onGooglePressed,
    this.onMicrosoftPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: AppRadius.extraLarge,
        border: .all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
            blurRadius: 30.0,
            offset: const Offset(0.0, 10.0),
          ),
        ],
      ),
      child: Padding(
        padding: .all(isSmallScreen ? 12.0 : 20.0),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: .min,
            crossAxisAlignment: .stretch,
            children: [
              // Welcome Header
              _buildHeader(context),
              const SizedBox(height: 32.0),

              // Email Field
              LoginEmailField(controller: emailController),
              const SizedBox(height: 20.0),

              // Password Field - WITH ENTER SUPPORT
              LoginPasswordField(
                controller: passwordController,
                onSubmitted: onLoginPressed,
              ),
              const SizedBox(height: 16.0),

              // Remember Me & Forgot Password
              /*LoginRememberSection(
                rememberMe: rememberMe,
                onRememberChanged: onRememberChanged,
                onForgotPassword: onForgotPassword,
              ),*/
              //const SizedBox(height: 32),

              Row(
                children: [
                  CustomSquareSwitch(
                    value: rememberMe,
                    onChanged: onRememberChanged,
                    activeColor: AppColors.primary,
                  ),
                  const SizedBox(width: 12.0),
                  InkWell(
                    onTap: () {
                      onRememberChanged(!rememberMe);
                    },
                    child: Text(
                      'rememberMe'.tr(),
                      style: AppTextStyles.bodyMedium(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16.0),
              // Login Button
              LoginButton(
                isLoading: isLoading,
                onPressed: onLoginPressed,
              ),
              const SizedBox(height: 24.0),

              Row(
                spacing: 5.0,
                children: [
                  Text("dontHaveAccount".tr(), style: AppTextStyles.heading4(context).copyWith(fontWeight: .normal)),
                  Text("contactSupport".tr(), style: AppTextStyles.heading4(context)),
                ],
              ),
              // Social Login Buttons
              /*LoginSocialButtons(
                onGooglePressed: onGooglePressed,
                onMicrosoftPressed: onMicrosoftPressed,
              ),*/
              //const SizedBox(height: 24),

              // Sign Up Link
              //LoginSignUpLink(onSignUpPressed: onSignUpPressed),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(
          'welcomeBack'.tr(),
          style: AppTextStyles.heading2(context).copyWith(color: AppColors.secondary),
          textAlign: TextAlign.center,
        ),
        Text(
          'enter2Continue'.tr(),
          style: AppTextStyles.textSecondary(context),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}