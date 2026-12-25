import 'package:flutter/material.dart';

class AppPalette {
  static const deepBlack = Color(0xFF0B0B0B);
  static const charcoal = Color(0xFF171717);
  static const luxuryGold = Color(0xFFD69E10);
  static const champagneGold = Color(0xFFF3C41F);
  static const bronzeGold = Color(0xFFBE7C36);
  static const paleGold = Color(0xFFE8C252);
  static const white = Color(0xFFFFFFFF);
  static const lightGray = Color(0xFFB3B3B3);
  static const borderGray = Color(0xFF333333);

  /// Left-to-right gold, matching the salon palette.
  static const goldGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [luxuryGold, champagneGold, bronzeGold, paleGold],
    stops: [0, 0.30, 0.62, 1],
  );

  /// Text and icons that sit on a gold fill.
  static const inkLight = deepBlack;
  static const boneLight = deepBlack;
  static const surfaceLight = charcoal;
  static const brassLight = luxuryGold;
  static const goldLight = champagneGold;
  static const mossLight = luxuryGold;
  static const clayLight = champagneGold;
  static const mistLight = borderGray;

  static const inkDark = deepBlack;
  static const boneDark = deepBlack;
  static const surfaceDark = charcoal;
  static const brassDark = luxuryGold;
  static const goldDark = champagneGold;
  static const mossDark = luxuryGold;
  static const clayDark = champagneGold;
  static const mistDark = borderGray;

  static const textOnDark = white;

  static Color photoScrim({double alpha = 0.84}) {
    return deepBlack.withValues(alpha: alpha);
  }
}
