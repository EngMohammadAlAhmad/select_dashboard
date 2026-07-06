import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_button_styles.dart';
import 'package:select_dashboard/core/themes/app_text_styles.dart';
import 'package:select_dashboard/core/widgets/general_button.dart';

class LoginButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onPressed;

  const LoginButton({
    super.key,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GeneralButton(loading: isLoading, onPressed: onPressed, title: 'login');
  }
}

/// Social login buttons section
class LoginSocialButtons extends StatelessWidget {
  final VoidCallback? onGooglePressed;
  final VoidCallback? onMicrosoftPressed;

  const LoginSocialButtons({
    super.key,
    this.onGooglePressed,
    this.onMicrosoftPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // Divider
        Row(
          children: [
            Expanded(
              child: Divider(
                color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              ),
            ),
            Padding(
              padding: const .symmetric(horizontal: 16.0),
              child: Text('OR', style: AppTextStyles.caption(context)),
            ),
            Expanded(
              child: Divider(
                color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24.0),

        // Social Buttons
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onGooglePressed,
                style: AppButtonStyles.outlinedSecondary(context),
                icon: const Icon(Icons.g_mobiledata, size: 24.0),
                label: const Text('Google'),
              ),
            ),
            const SizedBox(width: 12.0),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onMicrosoftPressed,
                style: AppButtonStyles.outlinedSecondary(context),
                icon: const Icon(Icons.window, size: 20.0),
                label: const Text('Microsoft'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Sign up link at bottom
class LoginSignUpLink extends StatelessWidget {
  final VoidCallback onSignUpPressed;

  const LoginSignUpLink({
    super.key,
    required this.onSignUpPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: .center,
      children: [
        Text(
          'Don\'t have an account? ',
          style: AppTextStyles.bodySmall(context),
        ),
        TextButton(
          onPressed: onSignUpPressed,
          style: AppButtonStyles.text(context).copyWith(
            padding: WidgetStateProperty.all(
              const .symmetric(horizontal: 4.0, vertical: 0.0),
            ),
          ),
          child: Text(
            'Sign up',
            style: AppTextStyles.bodySmall(context).copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: .w700,
            ),
          ),
        ),
      ],
    );
  }
}
