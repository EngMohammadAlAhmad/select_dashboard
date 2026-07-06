import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_radius.dart';

/// Small helper widget to build each side menu item
class SideMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const SideMenuItem({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      child: Center(
        child: Material(
          borderRadius: AppRadius.medium,
          color: selected ? colorScheme.surface : Colors.transparent,
          child: ListTile(
            dense: true,
            leading: Icon(
              icon,
              color: selected ? colorScheme.secondary : colorScheme.surface,
            ),
            title: Text(
              label,
              style: TextStyle(
                color: selected ? colorScheme.secondary : colorScheme.surface,
                fontWeight: selected ? .bold : .normal,
                fontSize: 16.0,
              ),
            ),
            onTap: onTap,
          ),
        ),
      ),
    );
  }
}