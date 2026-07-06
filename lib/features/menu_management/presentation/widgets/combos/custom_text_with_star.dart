import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/widgets/custom_text_field.dart';

Widget buildItemNameFields({
  required String title,
  required TextEditingController titleController,
}) {
  return Column(
    crossAxisAlignment: .start,
    children: [
      Row(
        spacing: 3.0,
        children: [
          Text(
            title.tr(),
            style: const TextStyle(
              fontWeight: .w600,
              fontSize: 14,
            ),
          ),
          const Text(
            '*',
            style: TextStyle(
              fontWeight: .w600,
              fontSize: 14,
              color: Colors.red,
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      CustomTextField(
        controller: titleController,
        hintText: 'itemNameHint'.tr(),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'itemNameRequired'.tr();
          }
          return null;
        },
      ),
      const SizedBox(height: 16),
      Row(
        spacing: 3.0,
        children: [
          Text(
            'itemNameArabic'.tr(),
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const Text(
            '*',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Colors.red,
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      CustomTextField(
        controller: titleController,
        hintText: 'itemArabicHint'.tr(),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'itemArabicNameRequired'.tr();
          }
          return null;
        },
      ),
    ],
  );
}