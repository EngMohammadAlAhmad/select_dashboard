import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:select_dashboard/core/routes/route_names.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';
import 'package:select_dashboard/features/menu_management/domain/entities/combos/combo_entity.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/combos/build_combo_image.dart';

class ViewComboScreen extends StatefulWidget {
  final ComboEntity comboEntity;
  final int restaurantId;

  const ViewComboScreen({
    super.key,
    required this.comboEntity,
    required this.restaurantId,
  });

  @override
  State<ViewComboScreen> createState() => _ViewComboScreenState();
}

class _ViewComboScreenState extends State<ViewComboScreen> {


  double _calculateOriginalValue() {
    double total = 0;
    for (var step in widget.comboEntity.comboSteps) {
      for (var item in step.items) {
        total += double.tryParse(item.originalPrice) ?? 0;
      }
    }
    return total;
  }

  double _calculateSavings() {
    return _calculateOriginalValue() - num.parse(widget.comboEntity.price);
  }

  double _calculateSavingsPercentage() {
    final original = _calculateOriginalValue();
    if (original <= 0) return 0;
    return (_calculateSavings() / original) * 100;
  }

  void _navigateToEdit(BuildContext context) {
    context.pop(); // Close view screen
    context.goNamed(
      RouteNames.edit_combo,
      extra: {
        'combo': widget.comboEntity,
        'restaurantId': widget.restaurantId,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final originalValue = _calculateOriginalValue();
    final savings = _calculateSavings();
    final savingsPercentage = _calculateSavingsPercentage();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        spacing: 5.0,
        children: [
          _buildHeader(context),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 30.0,
              children: [
                // Left Side - Combo Card
                Expanded(
                  flex: 2,
                  child: _buildComboCard(
                    context,
                    originalValue,
                    savings,
                    savingsPercentage,
                  ),
                ),

                // Right Side - Combo Details
                Expanded(
                  flex: 3,
                  child: _buildComboDetails(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5.0),
          child: Row(
            children: [
              InkWell(
                onTap: () => context.pop(),
                hoverColor: Colors.transparent,
                highlightColor: Colors.transparent,
                child: Text(
                  'combos'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Colors.grey,
                  ),
                ),
              ),
              Text(
                ' > ${'viewCombo'.tr()}',
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 5.0),
          child: ElevatedButton.icon(
            onPressed: () => _navigateToEdit(context),
            icon: const Icon(Icons.edit, size: 18.0),
            label: Text('editCombo'.tr()),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.medium,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildComboCard(
      BuildContext context,
      double originalValue,
      double savings,
      double savingsPercentage,
      ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadius.medium,
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Combo Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: Container(
                height: 200,
                width: double.infinity,
                color: Colors.grey.shade100,
                child: buildSmartImage(
                  imageValue: widget.comboEntity.image,
                  width: double.infinity,
                  height: 200,
                  placeholder: _buildImagePlaceholder(),
                ),
              ),
            ),

            // Combo Details
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16.0,
                children: [
                  // Combo Name & Status
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.comboEntity.name_en,
                          style: Theme.of(context).textTheme.displayLarge!.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.secondary,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15.0,
                          vertical: 3.0,
                        ),
                        decoration: BoxDecoration(
                          color: widget.comboEntity.isActive
                              ? Colors.green
                              : Colors.red,
                          borderRadius: AppRadius.large,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 8.0,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 6.0),
                            Text(
                              widget.comboEntity.isActive ? 'active'.tr() : 'InActive'.tr(),
                              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Description
                  if (widget.comboEntity.description_en != null &&
                      widget.comboEntity.description_en!.isNotEmpty)
                    Text(
                      widget.comboEntity.description_en!,
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: Colors.grey.shade600,
                        height: 1.5,
                      ),
                    )
                  else
                    Text(
                      'noDescription'.tr(),
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: Colors.grey.shade600,
                        height: 1.5,
                      ),
                    ),
                  // Pricing Section
                  Container(
                    padding: const .all(10.0),
                    decoration: BoxDecoration(
                      color: Color(0xFFA4F4CF).withValues(alpha: 0.3),
                      borderRadius: AppRadius.medium,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8.0,
                      children: [
                        _buildPriceRow(
                          context,
                          label: 'originalValue'.tr(),
                          value: originalValue.toStringAsFixed(2),
                          isOriginal: true,
                        ),
                        _buildPriceRow(
                          context,
                          label: 'sellingPrice'.tr(),
                          value: widget.comboEntity.price.toString(),
                          isPrimary: true,
                        ),
                      ],
                    ),
                  ),

                  // Savings Badge
                  if (savings > 0)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: AppRadius.small,
                      ),
                      child: Text(
                        '${'customerSaves'.tr()} ${savings.toStringAsFixed(2)} ${'syp'.tr()} (${savingsPercentage.toStringAsFixed(0)}%)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.green.shade700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Center(
      child: Icon(
        Icons.restaurant_menu,
        size: 60,
        color: Colors.grey.shade400,
      ),
    );
  }

  Widget _buildPriceRow(
      BuildContext context, {
        required String label,
        required String value,
        bool isOriginal = false,
        bool isPrimary = false,
      }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
            fontWeight: FontWeight.bold,
            color: isPrimary
                ? AppColors.secondary
                : isOriginal
                ? Colors.grey.shade600
                : AppColors.secondary,
            fontSize: isPrimary ? 24.0 : null,
            decoration: isOriginal ? TextDecoration.lineThrough : null,
          ),
        ),
        Text(
          ' ${'syp'.tr()}',
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade600,
            decoration: isOriginal ? TextDecoration.lineThrough : null,
          ),
        ),
      ],
    );
  }

  Widget _buildComboDetails(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'comboInclusionsAndRules'.tr(),
          style: Theme.of(context).textTheme.titleLarge!.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.secondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'howCustomersSeeCombo'.tr(),
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: ListView.separated(
            itemCount: widget.comboEntity.comboSteps.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final step = widget.comboEntity.comboSteps[index];
              return _buildStepCard(context, step, index + 1);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStepCard(
      BuildContext context,
      ComboStepEntity step,
      int stepNumber,
      ) {
    //final isMandatory = step.minSelection > 0;
    final selectionText = step.minSelection == step.maxSelection
        ? '(${'chooseExactly'.tr()} ${step.minSelection})'
        : '(${'choose'.tr()} ${step.minSelection > 0 ? 'upTo'.tr() : 'upTo'.tr()} ${step.maxSelection})';

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadius.medium,
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 5.0,
        children: [
          // Step Header
          Row(
            children: [
              Expanded(
                child: Text(
                  '${'step'.tr()} $stepNumber: ${step.nameEn}',
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.secondary,
                  ),
                ),
              ),
              /*if (isMandatory)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8.0,
                    vertical: 4.0,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: AppRadius.small,
                  ),
                  child: Text(
                    'Mandatory',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.orange.shade700,
                    ),
                  ),
                ),*/
            ],
          ),

          // Selection Rules
          Text(
            selectionText,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: Colors.grey.shade600,
            ),
          ),

          const Divider(height: 15.0),

          // Step Items
          ...step.items.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final isLast = index == step.items.length - 1;
            return _buildStepItem(context, item, isLast: isLast);
          }),
        ],
      ),
    );
  }

  Widget _buildStepItem(BuildContext context, ComboStepItemEntity item, {bool isLast = false}) {
    final hasModifiers = true;

    return Column(
      children: [
        Row(
          mainAxisAlignment: .spaceBetween,
          children: [
            Row(
              spacing: 10.0,
              children: [
                CircleAvatar(
                  radius: 10.0,
                  backgroundColor: Colors.greenAccent.withValues(alpha: 0.2),
                  child: Icon(
                    Icons.check,
                    size: 15.0,
                    color: Colors.green,
                  ),
                ),
                Text(
                  item.nameEn,
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    fontWeight: .w500,
                  ),
                ),
              ],
            ),
            if (hasModifiers)
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.1),
                    borderRadius: AppRadius.medium,
                  ),
                  child: Row(
                    mainAxisAlignment: .spaceBetween,
                    mainAxisSize: .min,
                    spacing: 3.0,
                    children: [
                      SvgPicture.asset('assets/icons/modifier.svg'),
                      Text(
                        'inheritsModifiers'.tr(),
                        style: Theme.of(context).textTheme.labelSmall!.copyWith(
                          color: AppColors.secondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            const Spacer(),
            Text(
              '${'max'.tr()} ${item.maxQuantity}',
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        if (!isLast) const Divider(height: 16.0, thickness: 0.2, color: Colors.grey),
      ],
    );
  }

}