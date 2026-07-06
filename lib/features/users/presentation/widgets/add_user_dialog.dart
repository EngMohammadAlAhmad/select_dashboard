import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:select_dashboard/core/enums/request_state.dart';
import 'package:select_dashboard/core/params/users/add_user_params.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/custom_text_field.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/users/presentation/blocs/user_management/user_management_bloc.dart';

class AddUserDialog extends StatefulWidget {
  final int restaurantId;

  const AddUserDialog({
    super.key,
    required this.restaurantId,
  });

  @override
  State<AddUserDialog> createState() => _AddUserDialogState();
}

class _AddUserDialogState extends State<AddUserDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String _selectedRole = 'admin';
  final List<String> _availableRoles = ['admin'];
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      final params = AddUserParams(
        restaurantId: widget.restaurantId,
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        role: _selectedRole,
      );
      context.read<UserManagementBloc>().add(AddUserEvent(params: params));
    }
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'nameReq'.tr();
    }
    if (value.trim().length < 2) {
      return 'nameValidation'.tr();
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'emailValidation'.tr();
    }
    final emailRegex = RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'emailValidation2'.tr();
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'passwordReq'.tr();
    }
    if (value.length < 6) {
      return 'passwordValidation2'.tr();
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UserManagementBloc, BaseState<dynamic>>(
      listener: (context, state) {
        if (state.requestStatus == RequestStatus.success) {
          Navigator.of(context).pop(true);
          SnackbarService.showSuccess(context, message: 'success'.tr());
        } else if (state.requestStatus == RequestStatus.error) {
          SnackbarService.showError(context, message: state.message ?? 'failed'.tr());
        }
      },
      builder: (context, state) {
        final isLoading = state.requestStatus == RequestStatus.loading;

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            width: 500,
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'addNewUser'.tr(),
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.secondary,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: isLoading ? null : () => Navigator.of(context).pop(),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'addUserHint'.tr(),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Name Field
                  CustomTextField(
                    controller: _nameController,
                    hintText: 'fullNameHint'.tr(),
                    validator: _validateName,
                    enabled: !isLoading,
                    prefixIcon: const Icon(Icons.person_outline, color: AppColors.primary),
                  ),
                  const SizedBox(height: 16),

                  // Email Field
                  CustomTextField(
                    controller: _emailController,
                    hintText: 'emailHint3'.tr(),
                    validator: _validateEmail,
                    enabled: !isLoading,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: const Icon(Icons.email_outlined, color: AppColors.primary),
                  ),
                  const SizedBox(height: 16),

                  // Password Field
                  CustomTextField(
                    controller: _passwordController,
                    hintText: 'userPasswordHint'.tr(),
                    validator: _validatePassword,
                    enabled: !isLoading,
                    obscureText: !_isPasswordVisible,
                    prefixIcon: const Icon(Icons.lock_outline, color: AppColors.primary),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordVisible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      ),
                      onPressed: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Role Section
                  Text(
                    'role'.tr(),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Role Radio Buttons
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: _availableRoles.map((role) {
                        return RadioListTile<String>(
                          title: Text(
                            role.toUpperCase(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          subtitle: Text(
                            _getRoleDescription(role),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          value: role,
                          groupValue: _selectedRole,
                          onChanged: isLoading ? null : (value) {
                            if (value != null) {
                              setState(() {
                                _selectedRole = value;
                              });
                            }
                          },
                          activeColor: AppColors.primary500,
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 32.0),

                  // Action Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: isLoading ? null : () => Navigator.of(context).pop(),
                        child: Text('cancel'.tr()),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: isLoading ? null : _handleSubmit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary500,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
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
                        )
                            : Text('addUser'.tr()),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _getRoleDescription(String role) {
    switch (role) {
      case 'admin':
        return 'adminRoleHint'.tr();
      default:
        return '';
    }
  }
}