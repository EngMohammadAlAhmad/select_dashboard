import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:select_dashboard/core/params/taxes/update_tax_type_params.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/taxes/domain/entities/tax_type_entity.dart';
import 'package:select_dashboard/features/taxes/presentation/blocs/tax/tax_bloc.dart';

class TaxEditDialog extends StatefulWidget {
  final TaxTypeEntity taxTypeEntity;
  final int restaurantId;

  const TaxEditDialog({
    super.key,
    required this.taxTypeEntity,
    required this.restaurantId,
  });

  @override
  State<TaxEditDialog> createState() => _TaxEditDialogState();
}

class _TaxEditDialogState extends State<TaxEditDialog> {
  late final TextEditingController _nameEnController;
  late final TextEditingController _nameArController;
  final _formKey = GlobalKey<FormState>();
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _nameEnController = TextEditingController(text: widget.taxTypeEntity.name_en);
    _nameArController = TextEditingController(text: widget.taxTypeEntity.name_ar);
    _isActive = widget.taxTypeEntity.isActive;
  }

  @override
  void dispose() {
    _nameEnController.dispose();
    _nameArController.dispose();
    super.dispose();
  }

  void _handleSave() {
    if (!_formKey.currentState!.validate()) return;

    context.read<TaxBloc>().add(
      UpdateTaxTypeEvent(
        params: UpdateTaxTypeParams(
          id: widget.taxTypeEntity.id,
          restaurantId: widget.restaurantId,
          name_en: _nameEnController.text.trim(),
          name_ar: _nameArController.text.trim(),
          isActive: _isActive,
        ),
        restaurantId: widget.restaurantId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TaxBloc, BaseState<dynamic>>(
      listener: (context, state) {
        if (state.isSuccess) {
          Navigator.of(context).pop(true);
          SnackbarService.showSuccess(context, message: state.message ?? 'success'.tr());
        } else if (state.isError) {
          SnackbarService.showError(context, message: state.message ?? 'failed'.tr());
        }
      },
      child: BlocBuilder<TaxBloc, BaseState<dynamic>>(
        builder: (context, state) {
          final isLoading = state.isLoading;

          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: AppRadius.large),
            child: Container(
              width: 520.0,
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      _buildHeader(context),
                      const SizedBox(height: 24.0),
                      const Divider(),
                      const SizedBox(height: 24.0),

                      // Form Fields
                      _buildFormFields(context),

                      const SizedBox(height: 24.0),

                      // Active/Inactive Switch
                      _buildStatusSwitch(context),

                      const SizedBox(height: 32.0),

                      // Actions
                      _buildActions(context, isLoading),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48.0,
          height: 48.0,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: AppRadius.medium,
          ),
          child: Icon(
            Icons.edit,
            color: AppColors.primary,
            size: 24.0,
          ),
        ),
        const SizedBox(width: 16.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'editTaxType'.tr(),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 4.0),
              Text(
                'updateTaxNameHint'.tr(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded),
          tooltip: 'cancel'.tr(),
          style: IconButton.styleFrom(
            backgroundColor: Colors.grey[100],
            foregroundColor: Colors.grey[700],
          ),
        ),
      ],
    );
  }

  Widget _buildFormFields(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // English Name
        TextFormField(
          controller: _nameEnController,
          decoration: _inputDecoration(
            context,
            label: 'taxNameEn'.tr(),
            hint: 'taxHint2'.tr(),
            icon: Icons.translate_rounded,
          ),
          textInputAction: TextInputAction.next,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'enNameReq'.tr();
            }
            if (value.trim().length < 2) {
              return 'nameValidation'.tr();
            }
            if (value.trim().length > 100) {
              return 'nameMaxValidation'.tr();
            }
            return null;
          },
        ),
        const SizedBox(height: 20.0),

        // Arabic Name
        TextFormField(
          controller: _nameArController,
          decoration: _inputDecoration(
            context,
            label: 'taxNameAr'.tr(),
            hint: 'taxExampleHintArabic'.tr(),
            icon: Icons.translate_rounded,
          ),
          textInputAction: TextInputAction.done,
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.right,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'arNameReq'.tr();
            }
            if (value.trim().length < 2) {
              return 'nameValidation'.tr();
            }
            if (value.trim().length > 100) {
              return 'nameMaxValidation'.tr();
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildStatusSwitch(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: AppRadius.medium,
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10.0),
            decoration: BoxDecoration(
              color: _isActive
                  ? Colors.green.withValues(alpha: 0.12)
                  : Colors.grey.withValues(alpha: 0.12),
              borderRadius: AppRadius.small,
            ),
            child: Icon(
              _isActive ? Icons.check_circle : Icons.cancel,
              color: _isActive ? Colors.green : Colors.grey,
              size: 20.0,
            ),
          ),
          const SizedBox(width: 14.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'taxStatus'.tr(),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 2.0),
                Text(
                  _isActive
                      ? 'activeTax'.tr()
                      : 'inActiveTax'.tr(),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Transform.scale(
            scale: 0.8,
            child: Switch(
              value: _isActive,
              onChanged: (value) {
                setState(() {
                  _isActive = value;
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

  InputDecoration _inputDecoration(
      BuildContext context, {
        required String label,
        required String hint,
        required IconData icon,
      }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Container(
        margin: const EdgeInsets.all(12.0),
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: AppRadius.small,
        ),
        child: Icon(icon, size: 18.0, color: AppColors.primary),
      ),
      border: OutlineInputBorder(
        borderRadius: AppRadius.medium,
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadius.medium,
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: AppRadius.medium,
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: AppRadius.medium,
        borderSide: BorderSide(color: Colors.red.shade300),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: AppRadius.medium,
        borderSide: BorderSide(color: Colors.red.shade400, width: 1.5),
      ),
      filled: true,
      fillColor: Colors.grey[50],
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
    );
  }

  Widget _buildActions(BuildContext context, bool isLoading) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: isLoading ? null : () => Navigator.of(context).pop(false),
          child: Text('cancel'.tr()),
        ),
        const SizedBox(width: 12.0),
        ElevatedButton.icon(
          onPressed: isLoading ? null : _handleSave,
          icon: isLoading
              ? const SizedBox(
            width: 18.0,
            height: 18.0,
            child: CircularProgressIndicator(
              strokeWidth: 2.0,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          )
              : const Icon(Icons.save_rounded, size: 18.0),
          label: Text(isLoading ? 'saving'.tr() : 'saveChanges'.tr()),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary500,
            foregroundColor: Colors.white,
            padding:
            const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
            shape:
            RoundedRectangleBorder(borderRadius: AppRadius.medium),
            elevation: 0.0,
          ),
        ),
      ],
    );
  }
}