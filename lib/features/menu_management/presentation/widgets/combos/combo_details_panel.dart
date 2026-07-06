import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/widgets/custom_text_field_with_star.dart';
import 'package:select_dashboard/core/widgets/image_upload_widget.dart';

class ComboDetailsPanel extends StatelessWidget {
  final TextEditingController comboNameEnController;
  final TextEditingController comboNameArController;
  final TextEditingController basePriceController;
  final TextEditingController descriptionEnController;
  final TextEditingController descriptionArController;
  final String? imageBase64;
  final ValueChanged<String>? onImageSelected;
  final VoidCallback? onImageRemoved;

  const ComboDetailsPanel({
    super.key,
    required this.comboNameEnController,
    required this.comboNameArController,
    required this.basePriceController,
    required this.descriptionEnController,
    required this.descriptionArController,
    this.imageBase64,
    this.onImageSelected,
    this.onImageRemoved,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const .all(24.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadius.medium,
        border: .all(color: AppColors.borderLight),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Text(
              'comboDetails'.tr(),
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                fontWeight: .bold,
              ),
            ),
            const SizedBox(height: 24.0),
            ImageUploadWidget(
              uploadType: ImageUploadType.combo,
              initialImageBase64: imageBase64,
              height: 200,
              customTipText: 'recommendedImageResolution'.tr(),
              onImageSelected: (result) {
                onImageSelected?.call(result.base64String);
              },
              onImageRemoved: () {
                onImageRemoved?.call();
              },
            ),
            const SizedBox(height: 24.0),
            CustomTextFieldWithStar(
              label: 'comboNameLabel'.tr(),
              hint: 'comboNameHint'.tr(),
              controller: comboNameEnController,
              isRequired: true,
            ),
            const SizedBox(height: 16.0),
            CustomTextFieldWithStar(
              label: 'comboArNameLabel'.tr(),
              hint: 'comboArNameHint'.tr(),
              controller: comboNameArController,
              textDirection: TextDirection.rtl,
              isRequired: true,
            ),
            const SizedBox(height: 16.0),
            CustomTextFieldWithStar(
              label: 'basePriceLabel'.tr(),
              hint: 'basePriceHint'.tr(),
              controller: basePriceController,
              keyboardType: TextInputType.number,
              isRequired: true,
            ),
            const SizedBox(height: 16.0),
            CustomTextFieldWithStar(
              label: 'description'.tr(),
              hint: 'comboDescHint'.tr(),
              controller: descriptionEnController,
              maxLines: 4,
              isRequired: false,
            ),
            const SizedBox(height: 16.0),
            CustomTextFieldWithStar(
              label: 'descriptionArabic'.tr(),
              hint: 'comboDescArHint'.tr(),
              controller: descriptionArController,
              maxLines: 4,
              textDirection: TextDirection.rtl,
              isRequired: false,
            ),
          ],
        ),
      ),
    );
  }
}