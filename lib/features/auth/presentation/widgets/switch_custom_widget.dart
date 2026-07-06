import 'package:flutter/material.dart';
import 'package:select_dashboard/core/themes/app_colors.dart';

class CustomSquareSwitch extends StatefulWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color activeColor;
  final double size;
  final double borderRadius;

  const CustomSquareSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor = AppColors.primary,
    this.size = 18.0,
    this.borderRadius = 4.0,
  });

  @override
  State<CustomSquareSwitch> createState() => _CustomSquareSwitchState();
}

class _CustomSquareSwitchState extends State<CustomSquareSwitch>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutBack,
      ),
    );

    // Set initial state
    if (widget.value) {
      _animationController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(CustomSquareSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      if (widget.value) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => widget.onChanged(!widget.value),
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: Container(
          decoration: BoxDecoration(
            color: widget.value ? widget.activeColor.withValues(alpha: 0.15) : Colors.transparent,
            border: .all(
              color: widget.activeColor,
              width: 1.0,
            ),
            borderRadius: .circular(widget.borderRadius),
          ),
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Icon(
              Icons.check,
              size: widget.size * 0.8,
              color: widget.activeColor,
            ),
          ),
        ),
      ),
    );
  }
}