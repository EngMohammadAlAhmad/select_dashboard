import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/themes/app_text_styles.dart';
import 'package:select_dashboard/core/themes/app_button_styles.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/custom_text_field.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/restaurants/domain/entities/restaurant_entity.dart';
import 'package:select_dashboard/features/restaurants/data/models/restaurant_model.dart';
import 'package:select_dashboard/features/restaurants/presentation/blocs/restaurant/restaurant_bloc.dart';
import 'package:select_dashboard/features/restaurants/presentation/blocs/restaurant_details/restaurant_details_bloc.dart';

class RestaurantDialog extends StatefulWidget {
  final RestaurantEntity? restaurant;
  final BuildContext? parentContext;
  const RestaurantDialog({super.key, this.restaurant, this.parentContext});

  bool get isEditMode => restaurant != null;

  @override
  State<RestaurantDialog> createState() => _RestaurantDialogState();
}

class _RestaurantDialogState extends State<RestaurantDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameArController;
  late TextEditingController _nameEnController;
  late TextEditingController _branchCodeController;
  late TextEditingController _addressController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _nameArController = TextEditingController(text: widget.restaurant?.name_ar ?? '');
    _nameEnController = TextEditingController(text: widget.restaurant?.name_en ?? '');
    _branchCodeController = TextEditingController(text: widget.restaurant?.branchCode ?? '');
    _addressController = TextEditingController(text: widget.restaurant?.address ?? '');
    _phoneController = TextEditingController(text: widget.restaurant?.phone ?? '');
    _emailController = TextEditingController(text: widget.restaurant?.email ?? '');
    _isActive = widget.restaurant?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameArController.dispose();
    _nameEnController.dispose();
    _branchCodeController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _handleSave() {
    if (_formKey.currentState!.validate()) {
      final model = RestaurantModel(
        id: widget.restaurant?.id ?? 0,
        parentId: widget.restaurant?.parentId ?? 0,
        name_ar: _nameArController.text.trim(),
        name_en: _nameEnController.text.trim(),
        branchCode: _branchCodeController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        isActive: _isActive,
        openingHours: widget.restaurant?.openingHours ?? '',
        locationMapUrl: widget.restaurant?.locationMapUrl ?? '',
        logoUrl: widget.restaurant?.logoUrl ?? '',
        timeZone: widget.restaurant?.timeZone ?? '',
        currency: widget.restaurant?.currency ?? '',
      );

      if (widget.isEditMode) {
        context.read<RestaurantDetailsBloc>().add(UpdateRestaurantEvent(restaurantModel: model));
      } else {
        context.read<RestaurantDetailsBloc>().add(AddRestaurantEvent(restaurantModel: model));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RestaurantDetailsBloc, BaseState>(
      listener: (context, state) {
        if (state.isSuccess) {
          // Refresh the restaurant list
          context.read<RestaurantBloc>().add(GetAllRestaurantsEvent());

          // Close the dialog
          Navigator.of(context).pop();

          // Show success message on the MAIN screen (outside dialog)
          WidgetsBinding.instance.addPostFrameCallback((_) {
            // Use the parent context if available and mounted, otherwise fallback
            final targetContext = (widget.parentContext != null && widget.parentContext!.mounted)
                ? widget.parentContext!
                : context;

            if (targetContext.mounted) {
              SnackbarService.showSuccess(targetContext, message: state.message ?? 'Success');
            }
          });
        } else if (state.isError) {
          // Show error INSIDE dialog - dialog stays open
          SnackbarService.showError(context, message: state.errorMessage);
        }
      },
      builder: (context, state) {
        final isLoading = state.isLoading;

        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: AppRadius.overMedium),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            width: 600.0,
            height: 700.0,
            child: Scaffold( // Nested Scaffold allows internal snackbars
              backgroundColor: Theme.of(context).colorScheme.surface,
              body: Padding(
                padding: const .all(24.0),
                child: Column(
                  children: [
                    _buildHeader(context),
                    const SizedBox(height: 25.0),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            spacing: 20.0,
                            crossAxisAlignment: .start,
                            children: [
                              CustomTextField(
                                label: 'nameEn'.tr(),
                                controller: _nameEnController,
                                prefixIcon: const Icon(Icons.store, color: AppColors.secondary),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) return 'nameEnValidation'.tr();
                                  return null;
                                },
                              ),
                              CustomTextField(
                                label: 'nameAr'.tr(),
                                controller: _nameArController,
                                prefixIcon: const Icon(Icons.store, color: AppColors.secondary),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) return 'nameArValidation'.tr();
                                  return null;
                                },
                              ),
                              CustomTextField(
                                label: 'branchCode'.tr(),
                                controller: _branchCodeController,
                                prefixIcon: const Icon(Icons.qr_code, color: AppColors.secondary),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) return 'branchCodeValidation'.tr();
                                  return null;
                                },
                              ),
                              CustomTextField(
                                label: 'email'.tr(),
                                controller: _emailController,
                                prefixIcon: const Icon(Icons.email, color: AppColors.secondary),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) return 'emailHint2'.tr();
                                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) return 'emailValidation2'.tr();
                                  return null;
                                },
                              ),
                              CustomTextField(
                                label: 'phone'.tr(),
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                forPhone: true,
                                prefixIcon: const Icon(Icons.phone, color: AppColors.secondary),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) return 'phoneValidation'.tr();
                                  return null;
                                },
                              ),
                              CustomTextField(
                                label: 'address'.tr(),
                                controller: _addressController,
                                keyboardType: TextInputType.text,
                                maxLines: 2,
                                prefixIcon: const Icon(Icons.location_on, color: AppColors.secondary),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) return 'addressValidation'.tr();
                                  return null;
                                },
                              ),
                              _buildStatusSwitch(),
                            ],
                          ),
                        ),
                      ),
                    ),
                    _buildFooter(context, isLoading),
                  ],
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
        SvgPicture.asset(
          widget.isEditMode ? 'assets/icons/edit_small.svg' : 'assets/icons/add_item_icon.svg',
          colorFilter: widget.isEditMode ? .mode(
            AppColors.secondary.withValues(alpha: 0.5),
            .srcIn,
          ) : null,
          width: widget.isEditMode ? 35.0 : null,
        ),
        const SizedBox(width: 12.0),
        Expanded(
          child: Text(
            widget.isEditMode ? 'editRestaurant'.tr() : 'addRestaurant'.tr(),
            style: Theme.of(context).textTheme.displayMedium!.copyWith(
              color: AppColors.secondary,
            ),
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

  Widget _buildStatusSwitch() {
    return Container(
      padding: const .all(16.0),
      decoration: BoxDecoration(
        borderRadius: AppRadius.medium,
        color: AppColors.secondary.withValues(alpha: 0.1),
      ),
      child: Row(
        children: [
          Icon(_isActive ? Icons.check_circle : Icons.cancel, color: _isActive ? Colors.green : Colors.red),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('restaurantStatus'.tr(), style: AppTextStyles.bodyLarge(context)),
                Text(_isActive ? 'active'.tr() : 'inActive'.tr(), style: AppTextStyles.textSecondary(context)),
              ],
            ),
          ),
          Transform.scale(
            scale: 0.8,
            child: Switch(value: _isActive, onChanged: (value) => setState(() => _isActive = value)),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context, bool isLoading) {
    return Padding(
      padding: const .only(top: 24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: isLoading ? null : () => Navigator.of(context).pop(),
            child: Text('cancel'.tr(), style: AppTextStyles.bodyMedium(context)),
          ),
          const SizedBox(width: 12.0),
          ElevatedButton.icon(
            onPressed: isLoading ? null : _handleSave,
            style: AppButtonStyles.primary(context),
            icon: isLoading
                ? const SizedBox(
              width: 18.0,
              height: 18.0,
              child: CircularProgressIndicator(
                strokeWidth: 2.0,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
                : Icon(widget.isEditMode ? CupertinoIcons.pencil_ellipsis_rectangle : Icons.add, size: 18.0),
            label: Text(
              widget.isEditMode ? 'save'.tr() : 'add'.tr(),
              style: AppTextStyles.bodyMedium(context).copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}