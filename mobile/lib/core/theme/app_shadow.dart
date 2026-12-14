import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppShadow {
  static List<BoxShadow> card(AppColors colors, {required bool dark}) {
    if (dark) {
      return [
        BoxShadow(
          color: colors.brass.withValues(alpha: 0.16),
          blurRadius: 22,
          offset: const Offset(0, 8),
        ),
      ];
    }
    return [
      BoxShadow(
        color: colors.brass.withValues(alpha: 0.06),
        blurRadius: 10,
        offset: const Offset(0, 2),
      ),
      BoxShadow(
        color: colors.ink.withValues(alpha: 0.05),
        blurRadius: 28,
        offset: const Offset(0, 12),
      ),
    ];
  }
}
