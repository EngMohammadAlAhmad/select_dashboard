import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/features/menu_management/data/models/combos/combo_step_models.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/combos/min_max_selector.dart';

class ItemsList extends StatelessWidget {
  final ComboStep step;
  final int stepIndex;
  final Function(int, int, int) onUpdateItemMax;
  final Function(int, int) onRemoveItemFromStep;

  const ItemsList({
    super.key,
    required this.step,
    required this.stepIndex,
    required this.onUpdateItemMax,
    required this.onRemoveItemFromStep,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = (context.locale).languageCode == 'ar';
    final screenWidth = MediaQuery.of(context).size.width;

    // Responsive flags
    final showActions = screenWidth >= 1300.0;
    final showMaxQty = screenWidth >= 1100.0;

    return Column(
      children: [
        // Table Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.borderLight, width: 0.5),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  'itemNameCapital'.tr(),
                  style: Theme.of(context).textTheme.labelSmall!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.secondaryTextLight,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'originalMenuPrice'.tr(),
                  style: Theme.of(context).textTheme.labelSmall!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.secondaryTextLight,
                  ),
                ),
              ),
              if (showMaxQty)
                Expanded(
                  child: Text(
                    'maxQTY'.tr(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.secondaryTextLight,
                    ),
                  ),
                ),
              if (showActions)
                Expanded(
                  child: Text(
                    'actions'.tr(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.secondaryTextLight,
                    ),
                  ),
                ),
            ],
          ),
        ),
        // Items
        ...step.items.asMap().entries.map((entry) {
          final itemIndex = entry.key;
          final item = entry.value;
          return Container(
            padding: const .all(10.0),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: AppColors.borderLight.withValues(alpha: 0.5)),
                left: BorderSide(color: AppColors.borderLight.withValues(alpha: 0.5)),
                right: BorderSide(color: AppColors.borderLight.withValues(alpha: 0.5)),
              ),
            ),
            child: Row(
              mainAxisSize: .min,
              children: [
                SvgPicture.asset('assets/icons/no_steps.svg', width: 30.0),
                const SizedBox(width: 5.0),
                Expanded(
                  flex: 3,
                  child: Text(
                    isArabic ? item.nameAr : item.nameEn,
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Flexible(
                  flex: screenWidth < 600.0 ? 1 : 2,
                  child: Container(
                    padding: const .symmetric(horizontal: 8.0, vertical: 2.0),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.1),
                      borderRadius: AppRadius.medium,
                    ),
                    child: Row(
                      mainAxisAlignment: .spaceBetween,
                      mainAxisSize: .min,
                      spacing: 5.0,
                      children: [
                        SvgPicture.asset('assets/icons/modifier.svg'),
                        Expanded(
                          child: Text(
                            'inheritsModifiers'.tr(),
                            style: Theme.of(context).textTheme.labelSmall!.copyWith(
                              color: AppColors.secondary,
                              fontSize: screenWidth < 400.0 ? 9.0 : 10.0,
                            ),
                            maxLines: 1,
                            overflow: .ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Spacer(),
                Expanded(
                  flex: 2,
                  child: Row(
                    children: [
                      Text(
                        item.originalPrice,
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          ' ${'syp'.tr()}',
                          style: Theme.of(context).textTheme.bodyMedium,
                          overflow: .ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                Spacer(),
                if (showMaxQty) ...[
                  MinMaxSelector(
                    label: 'max'.tr(),
                    value: item.maxQuantity,
                    onDecrement: () {
                      if (item.maxQuantity > 1) {
                        onUpdateItemMax(stepIndex, itemIndex, item.maxQuantity - 1);
                      }
                    },
                    onIncrement: () {
                      onUpdateItemMax(stepIndex, itemIndex, item.maxQuantity + 1);
                    },
                  ),
                  Spacer(),
                ],
                if (showActions) ...[
                  IconButton(
                    icon: SvgPicture.asset('assets/icons/delete_small.svg'),
                    onPressed: () => onRemoveItemFromStep(stepIndex, itemIndex),
                    color: AppColors.errorLight,
                    tooltip: 'removeItem'.tr(),
                  ),
                  const SizedBox(width: 5.0),
                ],
              ],
            ),
          );
        }),
      ],
    );
  }
}