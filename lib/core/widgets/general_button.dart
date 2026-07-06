import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class GeneralButton extends StatelessWidget {
  final bool loading;
  final VoidCallback onPressed;
  final String title;
  final double? width;
  const GeneralButton({super.key, required this.loading, required this.onPressed, required this.title, this.width});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50.0,
      width: width ?? 120.0,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        child: loading ? SizedBox(
          width: 20.0,
          height: 20.0,
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).colorScheme.primary,
            ),
            strokeWidth: 3.0,
          ),
        ) : Text(title.tr(), style: TextStyle(fontSize: 22.0, fontFamily: 'Baloo2')),
      ),
    );
  }
}
