import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:select_dashboard/core/enums/request_state.dart';
import 'package:select_dashboard/core/params/taxes/create_tax_type_params.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/taxes/presentation/blocs/tax/tax_bloc.dart';

class CreateTaxTypeDialog extends StatefulWidget {
  final int restaurantId;

  const CreateTaxTypeDialog({
    super.key,
    required this.restaurantId,
  });

  @override
  State<CreateTaxTypeDialog> createState() => _CreateTaxTypeDialogState();
}

class _CreateTaxTypeDialogState extends State<CreateTaxTypeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameEnController = TextEditingController();
  final _nameArController = TextEditingController();
  final _codeController = TextEditingController();

  String _selectedCalculationType = 'percentageBig'.tr();
  bool _isActive = true;
  bool _isLoading = false;

  final List<Map<String, dynamic>> _calculationTypes = [
    {
      'value': 'percentageBig'.tr(),
      'label': 'percentage'.tr(),
      'icon': Icons.percent,
      'description': 'percentageDescription'.tr(),
    },
    {
      'value': 'fixedBig'.tr(),
      'label': 'fixedLabel'.tr(),
      'icon': Icons.attach_money,
      'description': 'fixedDescription'.tr(),
    },
  ];

  @override
  void dispose() {
    _nameEnController.dispose();
    _nameArController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (!_formKey.currentState!.validate()) return;

    final params = CreateTaxTypeParams(
      restaurantId: widget.restaurantId,
      name_ar: _nameArController.text.trim(),
      name_en: _nameEnController.text.trim(),
      code: _codeController.text.trim().toUpperCase(),
      taxCalculationType: _selectedCalculationType.toUpperCase(),
      isActive: _isActive,
      createdBy: 1, // TODO: Get actual user ID from auth
    );

    context.read<TaxBloc>().add(CreateTaxTypeEvent(params: params, restaurantId: widget.restaurantId));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TaxBloc, BaseState<dynamic>>(
      listener: (context, state) {
        if (state.requestStatus == RequestStatus.loading) {
          setState(() => _isLoading = true);
        } else if (state.requestStatus == RequestStatus.success) {
          setState(() => _isLoading = false);
          Navigator.of(context).pop({
            'success': true,
            'message': 'success'.tr(),
          });
        } else if (state.requestStatus == RequestStatus.error) {
          setState(() => _isLoading = false);
          SnackbarService.showError(
            context,
            message: state.message ?? 'failedCreateTax'.tr(),
            title: 'failedCreateTax'.tr(),
          );
        }
      },
      child: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.large,
        ),
        child: Container(
          width: 600,
          constraints: const BoxConstraints(maxHeight: 700),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(context),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle('basicInfo'.tr()),
                        const SizedBox(height: 16.0),
                        _buildNameEnField(),
                        const SizedBox(height: 16.0),
                        _buildNameArField(),
                        const SizedBox(height: 16.0),
                        _buildCodeField(),

                        const SizedBox(height: 32.0),
                        _buildSectionTitle('taxConf'.tr()),
                        const SizedBox(height: 16.0),
                        _buildCalculationTypeSelector(),

                        const SizedBox(height: 32.0),
                        _buildSectionTitle('status'.tr()),
                        const SizedBox(height: 16.0),
                        _buildStatusToggle(),
                      ],
                    ),
                  ),
                ),
              ),
              _buildActions(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const .all(24.0),
      decoration: BoxDecoration(
        borderRadius: AppRadius.medium,
      ),
      child: Row(
        children: [
          Container(
            width: 48.0,
            height: 48.0,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: AppRadius.medium,
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              color: Colors.white,
              size: 24.0,
            ),
          ),
          const SizedBox(width: 16.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'createTaxType'.tr(),
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  'addNewConf'.tr(),
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    color: Colors.grey[600],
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
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16.0,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildNameEnField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: 'taxName'.tr(),
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontWeight: FontWeight.w500,
            ),
            children: [
              TextSpan(
                text: 'englishWithBraces'.tr(),
                style: const TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.normal,
                ),
              ),
              const TextSpan(
                text: ' *',
                style: TextStyle(color: Colors.red),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8.0),
        TextFormField(
          controller: _nameEnController,
          enabled: !_isLoading,
          decoration: InputDecoration(
            hintText: 'taxExampleHint'.tr(),
            prefixIcon: const Icon(Icons.label_outline, size: 20),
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
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: AppRadius.medium,
              borderSide: const BorderSide(color: Colors.red, width: 1),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'taxEnName'.tr();
            }
            if (value.trim().length < 2) {
              return 'taxEnNameHint'.tr();
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildNameArField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: 'taxName'.tr(),
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontWeight: FontWeight.w500,
            ),
            children: [
              TextSpan(
                text: 'arabicWithBraces'.tr(),
                style: const TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.normal,
                ),
              ),
              const TextSpan(
                text: ' *',
                style: TextStyle(color: Colors.red),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8.0),
        TextFormField(
          controller: _nameArController,
          enabled: !_isLoading,
          textDirection: TextDirection.rtl,
          decoration: InputDecoration(
            hintText: 'taxExampleHintArabic'.tr(),
            prefixIcon: const Icon(Icons.label_outline, size: 20),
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
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: AppRadius.medium,
              borderSide: const BorderSide(color: Colors.red, width: 1),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'taxArName'.tr();
            }
            if (value.trim().length < 2) {
              return 'taxEnNameHint'.tr();
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildCodeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: 'taxCode'.tr(),
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontWeight: FontWeight.w500,
            ),
            children: const [
              TextSpan(
                text: '*',
                style: TextStyle(color: Colors.red),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4.0),
        Text(
          'codeHint'.tr(),
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 8.0),
        TextFormField(
          controller: _codeController,
          enabled: !_isLoading,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            hintText: 'codeExampleHint'.tr(),
            prefixIcon: const Icon(Icons.qr_code_2_rounded, size: 20),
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
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: AppRadius.medium,
              borderSide: const BorderSide(color: Colors.red, width: 1),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          style: const TextStyle(
            fontFamily: 'monospace',
            fontWeight: FontWeight.w500,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'enterTaxCode'.tr();
            }
            if (value.trim().length < 2) {
              return 'codeValidation'.tr();
            }
            if (!RegExp(r'^[A-Z0-9_-]+$').hasMatch(value.trim().toUpperCase())) {
              return 'codeValidation2'.tr();
            }
            return null;
          },
          onChanged: (value) {
            _codeController.value = _codeController.value.copyWith(
              text: value.toUpperCase(),
              selection: TextSelection.collapsed(offset: value.length),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCalculationTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'calcType'.tr(),
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12.0),
        ..._calculationTypes.map((type) {
          final isSelected = _selectedCalculationType == type['value'];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: InkWell(
              onTap: _isLoading
                  ? null
                  : () => setState(() => _selectedCalculationType = type['value']),
              borderRadius: AppRadius.medium,
              child: Container(
                padding: const .all(16.0),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary.withValues(alpha: 0.08) : Colors.grey[50],
                  borderRadius: AppRadius.medium,
                  border: Border.all(
                    color: isSelected ? AppColors.primary : Colors.grey.shade300,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40.0,
                      height: 40.0,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : Colors.grey.shade300,
                        borderRadius: AppRadius.small,
                      ),
                      child: Icon(
                        type['icon'],
                        color: isSelected ? Colors.white : Colors.grey[600],
                        size: 20.0,
                      ),
                    ),
                    const SizedBox(width: 16.0),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            type['label'],
                            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isSelected ? AppColors.primary : Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4.0),
                          Text(
                            type['description'],
                            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      Icon(
                        Icons.check_circle,
                        color: AppColors.primary,
                        size: 24.0,
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStatusToggle() {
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
            width: 40.0,
            height: 40.0,
            decoration: BoxDecoration(
              color: _isActive ? Colors.green.shade100 : Colors.grey.shade200,
              borderRadius: AppRadius.small,
            ),
            child: Icon(
              _isActive ? Icons.check_circle : Icons.cancel,
              color: _isActive ? Colors.green : Colors.grey[600],
              size: 20.0,
            ),
          ),
          const SizedBox(width: 16.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'activeStatus'.tr(),
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  _isActive
                      ? 'activeHint'.tr()
                      : 'inActiveHint'.tr(),
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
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
              onChanged: _isLoading ? null : (value) => setState(() => _isActive = value),
              activeThumbColor: Theme.of(context).colorScheme.surface,
              activeTrackColor: Theme.of(context).colorScheme.secondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(
          top: BorderSide(color: Colors.grey.shade200),
        ),
        borderRadius: AppRadius.large,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 12.0,
              ),
            ),
            child: Text('cancel'.tr()),
          ),
          const SizedBox(width: 12.0),
          ElevatedButton(
            onPressed: _isLoading ? null : _handleSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 32.0,
                vertical: 12.0,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.medium,
              ),
            ),
            child: _isLoading
                ? const SizedBox(
              width: 20.0,
              height: 20.0,
              child: CircularProgressIndicator(
                strokeWidth: 2.0,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ) :  Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add, size: 18.0),
                const SizedBox(width: 8.0),
                Text('createTaxType'.tr()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}