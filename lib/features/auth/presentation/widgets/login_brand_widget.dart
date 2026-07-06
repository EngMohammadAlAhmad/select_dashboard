import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class LoginBrandSection extends StatelessWidget {
  const LoginBrandSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Logo Container
        //Image.asset('assets/images/logo_small.png', scale: 2.0),
        SvgPicture.asset('assets/images/banner.svg', width: 430.0),
        const SizedBox(height: 20.0),
        /*Text(
          'signInStatement'.tr(),
          style: AppTextStyles.textSecondary(context).copyWith(fontSize: 16),
        ),*/
      ],
    );
  }
}
