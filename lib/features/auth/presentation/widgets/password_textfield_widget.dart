import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_text_styles.dart';

class LoginPasswordField extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback? onSubmitted; // Add this parameter

  const LoginPasswordField({
    super.key,
    required this.controller,
    this.onSubmitted, // Add this parameter
  });

  @override
  State<LoginPasswordField> createState() => _LoginPasswordFieldState();
}

class _LoginPasswordFieldState extends State<LoginPasswordField> {
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: .start,
      children: [
        Text('password'.tr(), style: AppTextStyles.label(context)),
        const SizedBox(height: 8.0),
        TextFormField(
          controller: widget.controller,
          obscureText: _obscurePassword,
          style: AppTextStyles.bodyMedium(context),
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (value) {
            // Trigger login when Enter is pressed
            if (widget.onSubmitted != null) {
              widget.onSubmitted!();
            }
          },
          decoration: InputDecoration(
            hintText: 'passwordHint'.tr(),
            prefixIcon: Image.asset(
              'assets/icons/lock.png',
              color: Theme.of(context).colorScheme.primary,
              scale: 2.0,
            ),
            filled: true,
            fillColor: isDark
                ? const Color(0xFF0F172A)
                : const Color(0xFFF8FAFC),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'passwordValidation1'.tr();
            }
            if (value.length < 6) {
              return 'passwordValidation2'.tr();
            }
            return null;
          },
        ),
      ],
    );
  }
}