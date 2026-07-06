import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/core/widgets/custom_text_field.dart';
import 'package:select_dashboard/features/menu_management/data/models/combos/combo_step_models.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/combos/items_list_widget.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/combos/min_max_selector.dart';

class StepCard extends StatelessWidget {
  final ComboStep step;
  final int stepIndex;
  final Function(int) onRemoveStep;
  final Function(int, String) onUpdateStepNameEn;
  final Function(int, String) onUpdateStepNameAr;
  final Function(int, int) onUpdateStepMin;
  final Function(int, int) onUpdateStepMax;
  final Function(int, int, int) onUpdateItemMax;
  final Function(int) onOpenSelectItemsDialog;
  final Function(int, int) onRemoveItemFromStep;

  final TextEditingController nameEnController;
  final TextEditingController nameArController;

  const StepCard({
    super.key,
    required this.step,
    required this.stepIndex,
    required this.onRemoveStep,
    required this.onUpdateStepNameEn,
    required this.onUpdateStepNameAr,
    required this.onUpdateStepMin,
    required this.onUpdateStepMax,
    required this.onUpdateItemMax,
    required this.onOpenSelectItemsDialog,
    required this.onRemoveItemFromStep,
    required this.nameEnController,
    required this.nameArController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadius.medium,
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          Container(
            height: 50.0,
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12.0),
                topRight: Radius.circular(12.0),
              ),
            ),
            child: Row(
              spacing: 5.0,
              children: [
                // English Step Name
                Expanded(
                  child: SizedBox(
                    height: 35.0,
                    child: CustomTextField(
                      controller: nameEnController,
                      onChanged: (value) => onUpdateStepNameEn(stepIndex, value),
                      hintText: 'stepName'.tr(
                        args: [step.stepNumber.toString()],
                      ),
                      fillColor: Colors.white,
                      borderColor: AppColors.grey.withValues(alpha: 0.3),
                      verticalContentPadding: 5.0,
                    ),
                  ),
                ),
                // Arabic Step Name
                Expanded(
                  child: SizedBox(
                    height: 35.0,
                    child: CustomTextField(
                      controller: nameArController,
                      onChanged: (value) => onUpdateStepNameAr(stepIndex, value),
                      hintText: 'groupName'.tr(
                        args: [step.stepNumber.toString()],
                      ),
                      textDirection: TextDirection.rtl,
                      fillColor: Colors.white,
                      borderColor: AppColors.grey.withValues(alpha: 0.3),
                      verticalContentPadding: 5.0,
                    ),
                  ),
                ),
                // Min/Max selectors...
                MinMaxSelector(
                  label: 'min'.tr(),
                  value: step.minSelection,
                  onIncrement: () => onUpdateStepMin(stepIndex, step.minSelection + 1),
                  onDecrement: () {
                    if (step.minSelection > 0) {
                      onUpdateStepMin(stepIndex, step.minSelection - 1);
                    }
                  },
                ),
                MinMaxSelector(
                  label: 'max'.tr(),
                  value: step.maxSelection,
                  onIncrement: () => onUpdateStepMax(stepIndex, step.maxSelection + 1),
                  onDecrement: () {
                    if (step.maxSelection > step.minSelection) {
                      onUpdateStepMax(stepIndex, step.maxSelection - 1);
                    }
                  },
                ),
              ],
            ),
          ),
          // ... rest of the widget
          if (step.items.isEmpty)
            _buildEmptyItemsState(context)
          else
            ItemsList(
              step: step,
              stepIndex: stepIndex,
              onUpdateItemMax: onUpdateItemMax,
              onRemoveItemFromStep: onRemoveItemFromStep,
            ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              spacing: 3.0,
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => onOpenSelectItemsDialog(stepIndex),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text('selectMenuItems'.tr()),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.secondary,
                      side: BorderSide(color: AppColors.secondary, width: 1.5),
                      minimumSize: const Size(double.infinity, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.small,
                      ),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    _showDeleteConfirmation(context);
                  },
                  child: CircleAvatar(
                    backgroundColor: Colors.red.withValues(alpha: 0.1),
                    child: SvgPicture.asset('assets/icons/delete_button.svg', height: 40.0),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyItemsState(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: const EdgeInsets.all(32.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadius.small,
        border: Border.all(color: AppColors.borderLight, style: BorderStyle.solid),
      ),
      child: Column(
        children: [
          Icon(
            Icons.layers_outlined,
            size: 48,
            color: AppColors.secondaryTextLight.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 12),
          Text(
            'noItemsAddedYet'.tr(),
            style: Theme.of(context).textTheme.titleSmall!.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'itemsHint'.tr(),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: AppColors.secondaryTextLight,
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(
            'deleteStep'.tr(),
            style: Theme.of(context).textTheme.titleLarge!.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'deleteStepHint'.tr(),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.medium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('cancel'.tr()),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                onRemoveStep(stepIndex);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.errorLight,
                foregroundColor: Colors.white,
              ),
              child: Text('delete'.tr()),
            ),
          ],
        );
      },
    );
  }

}