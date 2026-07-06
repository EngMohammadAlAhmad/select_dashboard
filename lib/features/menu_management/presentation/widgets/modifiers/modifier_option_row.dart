import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';

class ModifierOptionRow extends StatelessWidget {
  final dynamic option;
  final bool isActive;
  final VoidCallback onToggle;

  const ModifierOptionRow({
    super.key,
    required this.option,
    required this.isActive,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 45.0,
      padding: const .symmetric(horizontal: 20.0),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey[100]!),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              option.nameEn ?? option.nameEn ?? '',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF2D3142),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '+${option.price ?? 0} ${'syp'.tr()}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: .w600,
                color: Colors.green,
              ),
            ),
          ),
          SizedBox(
            width: 120,
            child: Row(
              children: [
                Transform.scale(
                  scaleX: 0.8,
                  scaleY: 0.7,
                  child: Switch(
                    value: isActive,
                    onChanged: (_) => onToggle(),
                    activeThumbColor: Theme.of(context).colorScheme.surface,
                    activeTrackColor: Theme.of(context).colorScheme.secondary,
                    inactiveThumbColor: Colors.grey[400],
                    inactiveTrackColor: Colors.grey[300],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const .symmetric(
                    horizontal: 8.0,
                    vertical: 4.0,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? Colors.green.withValues(alpha: 0.1)
                        : Colors.red.withValues(alpha: 0.1),
                    borderRadius: AppRadius.small,
                  ),
                  child: Text(
                    isActive ? 'Active' : 'Hidden',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: .w600,
                      color: isActive ? Colors.green[700] : Colors.red[600],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}