import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppShadow {
  static List<BoxShadow> card(AppColors colors, {required bool dark}) {
    return [
      BoxShadow(
        color: colors.ink.withValues(alpha: dark ? 0.45 : 0.35),
        blurRadius: 18,
        offset: const Offset(0, 8),
      ),
    ];
  }
}
