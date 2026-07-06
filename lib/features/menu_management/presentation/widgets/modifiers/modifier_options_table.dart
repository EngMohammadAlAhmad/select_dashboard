import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/features/menu_management/presentation/widgets/modifiers/modifier_option_row.dart';

class ModifierOptionsTable extends StatelessWidget {
  final List<dynamic> options;
  final bool Function(int optionId, bool defaultValue) getOptionActiveState;
  final void Function(int optionId, bool currentValue) onToggleOption;

  const ModifierOptionsTable({
    super.key,
    required this.options,
    required this.getOptionActiveState,
    required this.onToggleOption,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Table header
        Container(
          padding: const .symmetric(horizontal: 20.0, vertical: 12.0),
          margin: const .symmetric(horizontal: 10.0),
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: const .only(
              topLeft: Radius.circular(16.0),
              topRight: Radius.circular(16.0),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  'optionName'.tr(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: .w600,
                    color: Colors.grey[700],
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'price'.tr(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: .w600,
                    color: Colors.grey[700],
                  ),
                ),
              ),
              SizedBox(
                width: 120,
                child: Text(
                  '    ${'status'.tr()}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: .w600,
                    color: Colors.grey[700],
                  ),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),

        Container(
          margin: const .symmetric(horizontal: 10.25),
          decoration: BoxDecoration(
            border: .all(color: Colors.grey[300]!, width: 0.5),
            borderRadius: const .only(
              bottomLeft: Radius.circular(16.0),
              bottomRight: Radius.circular(16.0),
            ),
          ),
          child: Column(
            children: options.map((option) {
              final isActive = getOptionActiveState(option.id, option.isActive ?? true);
              return ModifierOptionRow(
                option: option,
                isActive: isActive,
                onToggle: () => onToggleOption(option.id, isActive),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 8),
      ],
    );
  }
}