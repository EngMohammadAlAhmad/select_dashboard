import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:select_dashboard/core/params/menu_management/add_category_params.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/themes/app_text_styles.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/custom_text_field.dart';
import 'package:select_dashboard/core/widgets/image_upload_widget.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/catalog_bloc/catalog_bloc.dart';
import 'package:select_dashboard/core/widgets/custom_button.dart';

class AddCategoryDialog extends StatefulWidget {
  final int restaurantId;

  const AddCategoryDialog({
    super.key,
    required this.restaurantId,
  });

  @override
  State<AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<AddCategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _categoryNameController = TextEditingController();
  final _categoryNameArController = TextEditingController();

  String? _selectedImageBase64;
  bool _isAvailable = true;

  @override
  void dispose() {
    _categoryNameController.dispose();
    _categoryNameArController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedImageBase64 == null || _selectedImageBase64!.isEmpty) {
      SnackbarService.show(context, message: 'pleaseSelectImage'.tr());
      return;
    }

    context.read<CatalogBloc>().add(
      AddCategoryEvent(
        params: AddCategoryParams(
          restaurantId: widget.restaurantId,
          nameEn: _categoryNameController.text.trim(),
          nameAr: _categoryNameArController.text.trim(),
          image: _selectedImageBase64!,
          isActive: _isAvailable,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CatalogBloc, BaseState<dynamic>>(
      listenWhen: (previous, current) =>
      previous.requestStatus != current.requestStatus,
      listener: (context, state) {
        if (state.isSuccess) {
          final data = state.data as Map<String, dynamic>?;
          final message = data?['message'] as String? ?? 'Category created successfully';
          final newCategoryId = data?['categoryId'] as int?;

          SnackbarService.showSuccess(context, message: message);

          context.read<CatalogBloc>().add(
            GetAllCategoriesEvent(restaurantId: widget.restaurantId),
          );

          Future.delayed(const Duration(milliseconds: 600), () {
            if (mounted) Navigator.of(context).pop(newCategoryId);
          });
        }

        if (state.isError) {
          SnackbarService.showError(context, message: state.errorMessage);
        }
      },
      builder: (context, state) {
        final isLoading = state.isLoading;

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.overMedium,
          ),
          child: SizedBox(
            width: 540,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(context),
                      const SizedBox(height: 24.0),
                      _buildCategoryNameFields(),
                      const SizedBox(height: 20.0),
                      ImageUploadWidget(
                        uploadType: ImageUploadType.category,
                        onImageSelected: (result) {
                          setState(() {
                            _selectedImageBase64 = result.base64String;
                          });
                        },
                        onImageRemoved: () {
                          setState(() {
                            _selectedImageBase64 = null;
                          });
                        },
                      ),
                      const SizedBox(height: 20.0),
                      _buildAvailabilityToggle(),
                      const SizedBox(height: 24.0),
                      _buildActionButtons(context, isLoading),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        SvgPicture.asset('assets/icons/add_category_icon.svg'),
        const SizedBox(width: 16.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'createNewCategory'.tr(),
                style: AppTextStyles.heading2(context).copyWith(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'createNewMenuCategory'.tr(),
                style: AppTextStyles.bodyMedium(context).copyWith(
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
        CircleAvatar(
          backgroundColor: AppColors.secondary.withValues(alpha: 0.05),
          child: IconButton(
            icon: const Icon(Icons.close, color: AppColors.secondaryTextLight),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryNameFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 3.0,
          children: [
            Text(
              'categoryName'.tr(),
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
          controller: _categoryNameController,
          hintText: 'categoryNameHint'.tr(),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'categoryNameRequired'.tr();
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        Row(
          spacing: 3.0,
          children: [
            Text(
              'categoryNameArabic'.tr(),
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
          controller: _categoryNameArController,
          hintText: 'categoryNameArabicHint'.tr(),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'categoryArabicNameRequired'.tr();
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildAvailabilityToggle() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.1),
        borderRadius: AppRadius.medium,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'availability'.tr(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'disablingHint'.tr(),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Transform.scale(
            scale: 0.8,
            child: Switch(
              value: _isAvailable,
              onChanged: (value) {
                setState(() {
                  _isAvailable = value;
                });
              },
              activeThumbColor: Theme.of(context).colorScheme.surface,
              activeTrackColor: Theme.of(context).colorScheme.secondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, bool isLoading) {
    return Row(
      children: [
        Expanded(
          child: CustomButton(
            text: 'cancel'.tr(),
            onPressed: isLoading ? null : () => Navigator.of(context).pop(),
            backgroundColor: Colors.grey.shade300,
            textColor: Colors.black87,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: CustomButton(
            text: 'createCategory'.tr(),
            onPressed: isLoading ? null : _handleSubmit,
            backgroundColor: AppColors.primary,
            isLoading: isLoading,
          ),
        ),
      ],
    );
  }
}