import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/features/menu_management/data/models/combos/combo_step_models.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/combos/steps_card.dart';

class ComboGroupsPanel extends StatelessWidget {
  final List<ComboStep> comboSteps;
  final VoidCallback onAddStep;
  final Function(int) onRemoveStep;
  final Function(int, String) onUpdateStepNameEn;
  final Function(int, String) onUpdateStepNameAr;
  final Function(int, int) onUpdateStepMin;
  final Function(int, int) onUpdateStepMax;
  final Function(int, int, int) onUpdateItemMax;
  final Function(int) onOpenSelectItemsDialog;
  final Function(int, int) onRemoveItemFromStep;
  final Map<int, TextEditingController> stepNameEnControllers;
  final Map<int, TextEditingController> stepNameArControllers;

  const ComboGroupsPanel({
    super.key,
    required this.comboSteps,
    required this.onAddStep,
    required this.onRemoveStep,
    required this.onUpdateStepNameEn,
    required this.onUpdateStepNameAr,
    required this.onUpdateStepMin,
    required this.onUpdateStepMax,
    required this.onUpdateItemMax,
    required this.onOpenSelectItemsDialog,
    required this.onRemoveItemFromStep,
    required this.stepNameEnControllers,
    required this.stepNameArControllers,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: comboSteps.isEmpty
              ? _buildEmptyStepsState(context)
              : _buildStepsList(context),
        ),
        const SizedBox(height: 5.0),
        _buildAddAnotherGroupButton(context),
        const SizedBox(height: 10.0),
      ],
    );
  }

  Widget _buildEmptyStepsState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset('assets/icons/no_steps.svg'),
          const SizedBox(height: 16),
          Text(
            'noSteps'.tr(),
            style: Theme.of(context).textTheme.titleMedium!.copyWith(
              color: AppColors.secondaryTextLight,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'createStepHint'.tr(),
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: AppColors.secondaryTextLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepsList(BuildContext context) {
    return ListView.builder(
      itemCount: comboSteps.length,
      itemBuilder: (context, index) {
        return StepCard(
          step: comboSteps[index],
          stepIndex: index,
          onRemoveStep: onRemoveStep,
          onUpdateStepNameEn: onUpdateStepNameEn,
          onUpdateStepNameAr: onUpdateStepNameAr,
          onUpdateStepMin: onUpdateStepMin,
          onUpdateStepMax: onUpdateStepMax,
          onUpdateItemMax: onUpdateItemMax,
          onOpenSelectItemsDialog: onOpenSelectItemsDialog,
          onRemoveItemFromStep: onRemoveItemFromStep,
          nameEnController: stepNameEnControllers[index]!,
          nameArController: stepNameArControllers[index]!,
        );
      },
    );
  }

  Widget _buildAddAnotherGroupButton(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onAddStep,
      icon: const Icon(Icons.add),
      label: Text('addAnotherGroupHint'.tr()),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.secondary,
        side: BorderSide(
          color: AppColors.secondary.withValues(alpha: 0.5),
          width: 2,
        ),
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.small,
        ),
      ),
    );
  }
}