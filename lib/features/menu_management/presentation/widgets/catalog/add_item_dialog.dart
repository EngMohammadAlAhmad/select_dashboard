import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:select_dashboard/core/params/menu_management/add_items_params.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/themes/app_text_styles.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/custom_text_field.dart';
import 'package:select_dashboard/core/widgets/image_upload_widget.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/catalog_bloc/catalog_bloc.dart';
import 'package:select_dashboard/core/widgets/custom_button.dart';

class AddItemDialog extends StatefulWidget {
  final int restaurantId;
  final int categoryId;

  const AddItemDialog({
    super.key,
    required this.restaurantId,
    required this.categoryId,
  });

  @override
  State<AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<AddItemDialog> {
  final _formKey = GlobalKey<FormState>();
  final _itemNameController = TextEditingController();
  final _itemNameArController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _descriptionArController = TextEditingController();
  final _priceController = TextEditingController();

  String? _selectedImageBase64;
  bool _isAvailable = true;

  @override
  void dispose() {
    _itemNameController.dispose();
    _itemNameArController.dispose();
    _descriptionController.dispose();
    _descriptionArController.dispose();
    _priceController.dispose();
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
      AddItemEvent(
        params: AddItemParams(
          restaurantId: widget.restaurantId,
          categoryId: widget.categoryId,
          nameEn: _itemNameController.text.trim(),
          nameAr: _itemNameArController.text.trim(),
          descriptionEn: _descriptionController.text.trim(),
          descriptionAr: _descriptionArController.text.trim(),
          price: _priceController.text.trim(),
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
      !previous.isSuccess && current.isSuccess && current.message != null,
      listener: (context, state) {
        if (state.isSuccess && state.message != null) {
          SnackbarService.showSuccess(context, message: state.message!);

          Future.delayed(const Duration(milliseconds: 600), () {
            if (mounted) Navigator.of(context).pop();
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
                      const SizedBox(height: 24),
                      _buildItemNameFields(),
                      const SizedBox(height: 20),
                      _buildDescriptionFields(),
                      const SizedBox(height: 20),
                      _buildPriceField(),
                      const SizedBox(height: 20),
                      ImageUploadWidget(
                        uploadType: ImageUploadType.item,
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
                      const SizedBox(height: 20),
                      _buildAvailabilityToggle(),
                      const SizedBox(height: 24),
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
        SvgPicture.asset('assets/icons/add_item_icon.svg'),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'addNewItem'.tr(),
                style: AppTextStyles.heading2(context).copyWith(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'createNewMenuItem'.tr(),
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

  Widget _buildItemNameFields() {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Row(
          spacing: 3.0,
          children: [
            Text(
              'itemName'.tr(),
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
          controller: _itemNameController,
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
          controller: _itemNameArController,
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

  Widget _buildDescriptionFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 3.0,
          children: [
            Text(
              'description'.tr(),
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
          controller: _descriptionController,
          hintText: 'descriptionHint'.tr(),
          maxLines: 3,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'descriptionRequired'.tr();
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        Row(
          spacing: 3.0,
          children: [
            Text(
              'descriptionArabic'.tr(),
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
          controller: _descriptionArController,
          hintText: 'descriptionArabicHint'.tr(),
          maxLines: 3,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'descriptionArabicRequired'.tr();
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildPriceField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 3.0,
          children: [
            Text(
              'priceSYP'.tr(),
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
          controller: _priceController,
          hintText: 'priceHint'.tr(),
          keyboardType: TextInputType.number,
          forPrice: true,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'priceValidation1'.tr();
            }
            final price = double.tryParse(value.trim());
            if (price == null || price <= 0) {
              return 'priceValidation2'.tr();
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
                  _isAvailable ? 'itemVisible'.tr() : 'itemNotVisible'.tr(),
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
            text: 'addItem'.tr(),
            onPressed: isLoading ? null : _handleSubmit,
            backgroundColor: AppColors.primary,
            isLoading: isLoading,
          ),
        ),
      ],
    );
  }
}