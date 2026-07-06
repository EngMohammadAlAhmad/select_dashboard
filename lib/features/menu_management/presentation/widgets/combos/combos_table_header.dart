import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class CombosTableHeader extends StatelessWidget {
  const CombosTableHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30.0,
      color: Colors.grey.withValues(alpha: 0.07),
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Row(
            children: [
              _buildHeaderCell(context, 'comboName'.tr(), flex: 3),
              _buildHeaderCell(context, 'basePrice'.tr(), flex: 2),
              _buildHeaderCell(context, 'statusCapital'.tr(), flex: 2),
              _buildHeaderCell(context, 'actions'.tr(), flex: 1),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeaderCell(BuildContext context, String title, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        title,
        style: Theme.of(context).textTheme.bodySmall!.copyWith(
          fontWeight: FontWeight.bold,
          color: Colors.grey,
        ),
      ),
    );
  }
}