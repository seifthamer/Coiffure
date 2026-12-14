import 'package:flutter/material.dart';

import '../../../core/theme/app_text.dart';

TextStyle loginText(
  BuildContext context, {
  required double size,
  FontWeight weight = FontWeight.w400,
  Color? color,
  double height = 1.35,
  double tracking = 0,
}) {
  final arabic = Localizations.localeOf(context).languageCode == 'ar';
  return appFont(
    arabic: arabic,
    display: false,
    size: size,
    weight: weight,
    height: height,
    color: color,
  ).copyWith(letterSpacing: arabic ? 0 : tracking);
}
