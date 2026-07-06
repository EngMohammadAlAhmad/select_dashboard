import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_button_styles.dart';
import 'package:select_dashboard/core/themes/app_text_styles.dart';

class LoginRememberSection extends StatelessWidget {
  final bool rememberMe;
  final ValueChanged<bool> onRememberChanged;
  final VoidCallback onForgotPassword;

  const LoginRememberSection({
    super.key,
    required this.rememberMe,
    required this.onRememberChanged,
    required this.onForgotPassword,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: .spaceBetween,
      children: [
        Row(
          children: [
            SizedBox(
              height: 20.0,
              width: 20.0,
              child: Checkbox(
                value: rememberMe,
                onChanged: (value) => onRememberChanged(value ?? false),
              ),
            ),
            const SizedBox(width: 8.0),
            Text('Remember me', style: AppTextStyles.bodySmall(context)),
          ],
        ),
        TextButton(
          onPressed: onForgotPassword,
          style: AppButtonStyles.text(context).copyWith(
            padding: WidgetStateProperty.all(
              const .symmetric(horizontal: 8.0, vertical: 4.0),
            ),
          ),
          child: Text(
            'Forgot password?',
            style: AppTextStyles.bodySmall(context).copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: .w600,
            ),
          ),
        ),
      ],
    );
  }
}