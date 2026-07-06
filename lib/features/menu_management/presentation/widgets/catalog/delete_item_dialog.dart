import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/menu_management/presentation/blocs/catalog_bloc/catalog_bloc.dart';
import 'package:select_dashboard/core/widgets/custom_button.dart';

class DeleteItemDialog extends StatelessWidget {
  final int itemId;
  final String itemName;
  final int restaurantId;
  final int categoryId;

  const DeleteItemDialog({
    super.key,
    required this.itemId,
    required this.itemName,
    required this.restaurantId,
    required this.categoryId,
  });

  void _handleDelete(BuildContext context) {
    context.read<CatalogBloc>().add(
      DeleteItemEvent(
        itemId: itemId,
        restaurantId: restaurantId,
        categoryId: categoryId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CatalogBloc, BaseState<dynamic>>(
      listenWhen: (previous, current) =>
      previous.requestStatus != current.requestStatus,
      listener: (context, state) {
        if (state.isSuccess && state.message != null) {
          SnackbarService.showSuccess(context, message: state.message!);
          Navigator.of(context).pop();
        }

        if (state.isError) {
          SnackbarService.showError(context, message: state.errorMessage);
        }
      },
      builder: (context, state) {
        final isLoading = state.isLoading;

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.extraLarge,
          ),
          child: Container(
            width: 450.0,
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset('assets/icons/delete.svg'),
                const SizedBox(height: 10.0),
                Text(
                  'deleteItem'.tr(),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),

                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.black54,
                      height: 1.5,
                    ),
                    children: [
                      TextSpan(text: 'areYouSureDeleteItem'.tr()),
                      TextSpan(
                        text: ' $itemName',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const TextSpan(text: '?\n'),
                      TextSpan(text: 'thisActionCannotBeUndone'.tr()),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        text: 'cancel'.tr(),
                        onPressed: isLoading
                            ? null
                            : () => Navigator.of(context).pop(),
                        backgroundColor: Colors.grey.shade300,
                        textColor: Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomButton(
                        text: 'delete'.tr(),
                        onPressed: isLoading ? null : () => _handleDelete(context),
                        backgroundColor: Colors.red,
                        isLoading: isLoading,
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