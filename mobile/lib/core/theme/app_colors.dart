import 'package:flutter/material.dart';

import 'app_palette.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.ink,
    required this.bone,
    required this.surface,
    required this.brass,
    required this.gold,
    required this.moss,
    required this.clay,
    required this.mist,
    required this.text,
    required this.muted,
  });

  final Color ink;
  final Color bone;
  final Color surface;
  final Color brass;
  final Color gold;
  final Color moss;
  final Color clay;
  final Color mist;
  final Color text;
  final Color muted;

  static const light = AppColors(
    ink: AppPalette.inkLight,
    bone: AppPalette.boneLight,
    surface: AppPalette.surfaceLight,
    brass: AppPalette.brassLight,
    gold: AppPalette.goldLight,
    moss: AppPalette.mossLight,
    clay: AppPalette.clayLight,
    mist: AppPalette.mistLight,
    text: AppPalette.white,
    muted: AppPalette.lightGray,
  );

  static const dark = AppColors(
    ink: AppPalette.inkDark,
    bone: AppPalette.boneDark,
    surface: AppPalette.surfaceDark,
    brass: AppPalette.brassDark,
    gold: AppPalette.goldDark,
    moss: AppPalette.mossDark,
    clay: AppPalette.clayDark,
    mist: AppPalette.mistDark,
    text: AppPalette.textOnDark,
    muted: AppPalette.lightGray,
  );

  @override
  AppColors copyWith({
    Color? ink,
    Color? bone,
    Color? surface,
    Color? brass,
    Color? gold,
    Color? moss,
    Color? clay,
    Color? mist,
    Color? text,
    Color? muted,
  }) {
    return AppColors(
      ink: ink ?? this.ink,
      bone: bone ?? this.bone,
      surface: surface ?? this.surface,
      brass: brass ?? this.brass,
      gold: gold ?? this.gold,
      moss: moss ?? this.moss,
      clay: clay ?? this.clay,
      mist: mist ?? this.mist,
      text: text ?? this.text,
      muted: muted ?? this.muted,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      ink: Color.lerp(ink, other.ink, t) ?? ink,
      bone: Color.lerp(bone, other.bone, t) ?? bone,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      brass: Color.lerp(brass, other.brass, t) ?? brass,
      gold: Color.lerp(gold, other.gold, t) ?? gold,
      moss: Color.lerp(moss, other.moss, t) ?? moss,
      clay: Color.lerp(clay, other.clay, t) ?? clay,
      mist: Color.lerp(mist, other.mist, t) ?? mist,
      text: Color.lerp(text, other.text, t) ?? text,
      muted: Color.lerp(muted, other.muted, t) ?? muted,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;
}
