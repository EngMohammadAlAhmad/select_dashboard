import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class LoginGradientBackground extends StatelessWidget {
  final Widget child;

  const LoginGradientBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    //final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        SvgPicture.asset('assets/images/background.svg'),
        Container(
          /*decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [
                const Color(0xFF0F172A),
                const Color(0xFF1E293B),
                const Color(0xFF0F172A),
              ]
                  : [
                const Color(0xFFF8FAFC),
                const Color(0xFFE0E7FF),
                const Color(0xFFF8FAFC),
              ],
            ),
          ),*/
          child: child,
        ),
      ],
    );
  }
}