import 'package:easy_localization/easy_localization.dart' hide TextDirection;import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:select_dashboard/core/params/menu_management/add_modifier_params.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/widgets/custom_text_field.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/modifiers/modifier_group_entity.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/modifier_bloc/modifier_bloc.dart';

class AddModifierOptionDialog extends StatefulWidget {
  final ModifierGroupEntity group;
  final int restaurantId;

  const AddModifierOptionDialog({
    super.key,
    required this.group,
    required this.restaurantId,
  });

  @override
  State<AddModifierOptionDialog> createState() => _AddModifierOptionDialogState();
}

class _AddModifierOptionDialogState extends State<AddModifierOptionDialog> {
  final TextEditingController _nameEnController = TextEditingController();
  final TextEditingController _nameArController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  bool _isActive = true;

  @override
  void dispose() {
    _nameEnController.dispose();
    _nameArController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  bool _isFormValid() {
    return _nameEnController.text.trim().isNotEmpty &&
        _nameArController.text.trim().isNotEmpty &&
        _priceController.text.trim().isNotEmpty &&
        double.tryParse(_priceController.text.trim()) != null;
  }

  void _handleSave() {
    if (!_isFormValid()) {
      SnackbarService.showWarning(context, message: 'pleaseFillFields'.tr());
      return;
    }

    context.read<ModifierBloc>().add(
      AddModifierEvent(
        params: AddModifierParams(
          groupId: widget.group.id,
          restaurantId: widget.restaurantId,
          nameAr: _nameArController.text.trim(),
          nameEn: _nameEnController.text.trim(),
          price: _priceController.text.trim(),
          isActive: _isActive,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ModifierBloc, ModifierState>(
      listenWhen: (previous, current) {
        return current is ModifierAddedState;
      },
      listener: (context, state) {
        if (state is ModifierAddedState && state.isSuccess) {
          Navigator.of(context).pop();
          SnackbarService.showSuccess(context, message: state.state.message ?? 'successAddModifier'.tr());
        }

        if (state is ModifierAddedState && state.isError) {
          SnackbarService.showError(context, message: '${'failedAddOption'.tr()} ${state.errorMessage}');
        }
      },
      builder: (context, state) {
        final isLoading = state is ModifierAddedState && state.isLoading;

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.extraLarge,
          ),
          child: Container(
            width: 500,
            padding: const .all(32.0),
            child: Column(
              mainAxisSize: .min,
              crossAxisAlignment: .start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(
                          'addNewOption'.tr(),
                          style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                            color: AppColors.secondary,
                            fontWeight: .bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${'to'.tr()} "${widget.group.nameEn}"',
                          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    CircleAvatar(
                      backgroundColor: AppColors.secondary.withValues(alpha: 0.05),
                      child: IconButton(
                        icon: const Icon(Icons.close, color: AppColors.secondaryTextLight),
                        onPressed: isLoading ? null : () => Navigator.of(context).pop(),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // English Name Field
                Text(
                  'optionNameEn'.tr(),
                  style: Theme.of(context).textTheme.titleSmall!.copyWith(
                    fontWeight: .bold,
                  ),
                ),
                const SizedBox(height: 8.0),
                CustomTextField(
                  controller: _nameEnController,
                  hintText: 'optionHintEn'.tr(),
                  enabled: !isLoading,
                ),

                const SizedBox(height: 20),

                // Arabic Name Field
                Text(
                  'optionNameAr'.tr(),
                  style: Theme.of(context).textTheme.titleSmall!.copyWith(
                    fontWeight: .bold,
                  ),
                ),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _nameArController,
                  hintText: 'optionHintAr'.tr(),
                  textDirection: TextDirection.rtl,
                  enabled: !isLoading,
                ),

                const SizedBox(height: 20),

                // Price Field
                Text(
                  'additionalPrice'.tr(),
                  style: Theme.of(context).textTheme.titleSmall!.copyWith(
                    fontWeight: .bold,
                  ),
                ),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _priceController,
                  hintText: 'additionalPriceHint'.tr(),
                  keyboardType: TextInputType.number,
                  enabled: !isLoading,
                  forPrice: true,
                ),

                const SizedBox(height: 24.0),

                // Active Status Toggle
                Container(
                  padding: const .all(16),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.05),
                    borderRadius: AppRadius.medium,
                  ),
                  child: Row(
                    children: [
                      Transform.scale(
                        scale: 0.8,
                        child: Switch(
                          value: _isActive,
                          onChanged: isLoading ? null : (value) => setState(() => _isActive = value),
                          activeThumbColor: Theme.of(context).colorScheme.surface,
                          activeTrackColor: Theme.of(context).colorScheme.secondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: .start,
                          children: [
                            Text(
                              'activeStatus'.tr(),
                              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                                fontWeight: .bold,
                              ),
                            ),
                            Text(
                              _isActive ? 'optionVisible'.tr() : 'optionHidden'.tr(),
                              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const .symmetric(
                          horizontal: 12.0,
                          vertical: 6.0,
                        ),
                        decoration: BoxDecoration(
                          color: _isActive ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
                          borderRadius: AppRadius.small,
                        ),
                        child: Text(
                          _isActive ? 'active'.tr() : 'hidden'.tr(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: .w600,
                            color: _isActive ? Colors.green[700] : Colors.red[600],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: isLoading ? null : () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadius.medium,
                          ),
                          side: BorderSide(color: Colors.grey[300]!),
                        ),
                        child: Text('cancel'.tr()),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _handleSave,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadius.medium,
                          ),
                        ),
                        child: isLoading
                            ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ) : Text('addOption'.tr()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}