import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_text_styles.dart';

class LoginEmailField extends StatelessWidget {
  final TextEditingController controller;

  const LoginEmailField({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: .start,
      children: [
        Text('emailOrUsername'.tr(), style: AppTextStyles.label(context)),
        const SizedBox(height: 8.0),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next, // Move to next field on Enter
          style: AppTextStyles.bodyMedium(context),
          decoration: InputDecoration(
            hintText: 'emailHint'.tr(),
            prefixIcon: Image.asset(
              'assets/icons/person.png',
              color: Theme.of(context).colorScheme.primary,
              scale: 2.0,
            ),
            filled: true,
            fillColor: isDark
                ? const Color(0xFF0F172A)
                : const Color(0xFFF8FAFC),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'emailValidation1'.tr();
            }
            final emailRegex = RegExp(
              r"^[a-zA-Z0-9.a-zA-Z0-9!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
            );
            if (!emailRegex.hasMatch(value)) {
              return 'emailValidation2'.tr();
            }
            return null;
          },
        ),
      ],
    );
  }
}