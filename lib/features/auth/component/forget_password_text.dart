import 'package:epkk_nganjuk/common/colors.dart';
import 'package:epkk_nganjuk/common/typography.dart';
import 'package:flutter/material.dart';
import 'package:zoom_tap_animation/zoom_tap_animation.dart';

class ForgetPasswordText extends StatelessWidget {
  final VoidCallback onTab;

  const ForgetPasswordText({super.key, required this.onTab});

  @override
  Widget build(BuildContext context) {
    return ZoomTapAnimation(
      onTap: onTab,
      child: Align(
        alignment: Alignment.centerRight,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TypographyStyles.bodyCaptionSemiBold(
              'Lupa password? ',
              color: TextColors.grey700,
            ),
            const Text(
              'Hubungi admin',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0066CC),
                decoration: TextDecoration.underline,
                decorationColor: Color(0xFF0066CC),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
