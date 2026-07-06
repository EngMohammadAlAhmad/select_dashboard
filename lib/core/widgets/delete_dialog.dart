import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';

class CustomDeleteDialog<B extends StateStreamable<S>, S> extends StatelessWidget {
  final String itemName;
  final String title;
  final String message;
  final VoidCallback onDelete;
  final bool Function(S)? isLoadingCheck;
  final bool Function(S)? isSuccessCheck;
  final String? Function(S)? errorMessageExtractor;
  final String? Function(S)? successMessageExtractor;

  const CustomDeleteDialog({
    super.key,
    required this.itemName,
    required this.onDelete,
    String? title,
    String? message,
    this.isLoadingCheck,
    this.isSuccessCheck,
    this.errorMessageExtractor,
    this.successMessageExtractor,
  })  : title = title ?? 'deleteItem',
        message = message ?? 'deleteHint';

  @override
  Widget build(BuildContext context) {
    // If BLoC type is provided, use BlocConsumer
    if (B != StateStreamable<S>) {
      return BlocConsumer<B, S>(
        listener: (context, state) {
          if (isSuccessCheck != null && isSuccessCheck!(state)) {
            // Show the SnackBar HERE, using the dialog's own context,
            // while it is still guaranteed to be mounted. We deliberately
            // do this before popping and before control ever returns to
            // whatever widget opened this dialog — that caller's context
            // (e.g. a list item like TaxCard) may already be gone by then
            // if this same success also caused a list refresh that removed it.
            final successMessage = successMessageExtractor?.call(state);
            if (successMessage != null && successMessage.isNotEmpty) {
              SnackbarService.showSuccess(
                context,
                message: successMessage,
                title: title,
              );
            }
            Navigator.of(context).pop(true);
          }
        },
        builder: (context, state) {
          final isLoading = isLoadingCheck?.call(state) ?? false;
          return _buildDialogContent(context, isLoading);
        },
      );
    }

    // Fallback without BLoC
    return _buildDialogContent(context, false);
  }

  Widget _buildDialogContent(BuildContext context, bool isLoading) {
    final isRTL = context.locale.languageCode == 'ar';

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.extraLarge,
      ),
      child: Container(
        width: 450.0,
        padding: const EdgeInsets.all(15.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset('assets/icons/delete.svg'),
            const SizedBox(height: 5.0),
            Text(
              isRTL ? '${title.tr()}؟' : '${title.tr()}?',
              style: Theme.of(context).textTheme.headlineLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10.0),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 15.0,
                  color: Colors.black54,
                  height: 1.5,
                ),
                children: [
                  TextSpan(text: message.tr()),
                  const TextSpan(text: ' '),
                  TextSpan(
                    text: itemName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  TextSpan(text: isRTL ? '؟\n' : '?\n'),
                  TextSpan(text: 'actionCannotBeDone'.tr()),
                ],
              ),
            ),
            const SizedBox(height: 20.0),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: isLoading ? null : () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade300,
                      foregroundColor: Colors.black87,
                      padding: const EdgeInsets.symmetric(vertical: 14.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.small,
                      ),
                    ),
                    child: Text('cancel'.tr()),
                  ),
                ),
                const SizedBox(width: 10.0),
                Expanded(
                  child: ElevatedButton(
                    onPressed: isLoading ? null : onDelete,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.small,
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                      height: 20.0,
                      width: 20.0,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.0,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                        : Text('delete'.tr()),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}