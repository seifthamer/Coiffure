import 'package:flutter/material.dart';

TextStyle appFont({
  required bool arabic,
  required bool display,
  required double size,
  FontWeight weight = FontWeight.w400,
  Color? color,
  double height = 1.35,
}) {
  final family = arabic ? 'Cairo' : (display ? 'Fraunces' : 'Inter');
  return TextStyle(
    fontFamily: family,
    fontFamilyFallback: arabic ? const ['Inter'] : const ['Cairo'],
    fontSize: size,
    height: height,
    fontWeight: weight,
    fontVariations: [FontVariation('wght', _axis(weight))],
    color: color,
  );
}

double _axis(FontWeight weight) {
  return switch (weight) {
    FontWeight.w500 => 500,
    FontWeight.w600 => 600,
    FontWeight.w700 => 700,
    _ => 400,
  };
}
