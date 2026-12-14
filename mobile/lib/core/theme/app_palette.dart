import 'package:flutter/material.dart';

class AppPalette {
  static const inkLight = Color(0xFF2A1822);
  static const boneLight = Color(0xFFFFF1F5);
  static const surfaceLight = Color(0xFFFFFBFC);
  static const brassLight = Color(0xFFD6336C);
  static const goldLight = Color(0xFFE0B07A);
  static const mossLight = Color(0xFF6E8B74);
  static const clayLight = Color(0xFFB23A55);
  static const mistLight = Color(0xFFF3D4DE);

  static const inkDark = Color(0xFF140C10);
  static const boneDark = Color(0xFF1C1016);
  static const surfaceDark = Color(0xFF2A1822);
  static const brassDark = Color(0xFFF2A3BE);
  static const goldDark = Color(0xFFF0D0A8);
  static const mossDark = Color(0xFFA3C2A8);
  static const clayDark = Color(0xFFF0A8B8);
  static const mistDark = Color(0xFF4A303C);

  static const textOnDark = boneLight;

  static Color photoScrim({double alpha = 0.84}) {
    final tone = Color.lerp(inkLight, brassLight, 0.34) ?? inkLight;
    return tone.withValues(alpha: alpha);
  }
}
