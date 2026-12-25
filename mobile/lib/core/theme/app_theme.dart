import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import '../widgets/sb_direction_icon.dart';
import 'app_colors.dart';
import 'app_text.dart';
import 'app_tokens.dart';

ThemeData buildAppTheme({
  required AppColors colors,
  required Brightness brightness,
  required bool arabic,
}) {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: colors.brass,
        brightness: brightness,
      ).copyWith(
        primary: colors.brass,
        onPrimary: colors.ink,
        primaryContainer: Color.alphaBlend(
          colors.brass.withValues(alpha: 0.16),
          colors.surface,
        ),
        onPrimaryContainer: colors.text,
        secondary: colors.gold,
        onSecondary: colors.ink,
        secondaryContainer: Color.alphaBlend(
          colors.gold.withValues(alpha: 0.2),
          colors.surface,
        ),
        onSecondaryContainer: colors.text,
        tertiary: colors.mist,
        onTertiary: colors.text,
        surface: colors.surface,
        onSurface: colors.text,
        error: colors.clay,
        onError: colors.ink,
        errorContainer: Color.alphaBlend(
          colors.clay.withValues(alpha: 0.18),
          colors.surface,
        ),
        onErrorContainer: colors.text,
        inversePrimary: colors.gold,
        inverseSurface: colors.text,
        onInverseSurface: colors.ink,
        surfaceContainerLowest: colors.bone,
        surfaceContainerLow: colors.surface,
        surfaceContainer: colors.surface,
        surfaceContainerHigh: colors.surface,
        surfaceContainerHighest: colors.mist,
        outline: colors.mist,
        outlineVariant: colors.mist,
        scrim: colors.bone,
        surfaceTint: const Color(0x00000000),
      );

  TextStyle style({
    required double size,
    bool display = false,
    FontWeight weight = FontWeight.w400,
    double height = 1.35,
  }) {
    return appFont(
      arabic: arabic,
      display: display,
      size: size,
      weight: weight,
      height: height,
      color: colors.text,
    ).copyWith(letterSpacing: arabic || !display ? 0 : -0.4);
  }

  final radius = BorderRadius.circular(AppRadius.control);
  final fieldBorder = OutlineInputBorder(
    borderRadius: radius,
    borderSide: BorderSide(color: colors.mist),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: colors.bone,
    extensions: [colors],
    splashFactory: InkRipple.splashFactory,
    splashColor: colors.brass.withValues(alpha: 0.12),
    highlightColor: colors.brass.withValues(alpha: 0.06),
    iconTheme: IconThemeData(color: colors.text, size: AppType.title),
    textTheme: TextTheme(
      displayLarge: style(
        size: AppType.display,
        display: true,
        weight: FontWeight.w600,
        height: 1.12,
      ),
      headlineMedium: style(
        size: AppType.headline,
        display: true,
        weight: FontWeight.w600,
        height: 1.18,
      ),
      titleLarge: style(
        size: AppType.title,
        display: true,
        weight: FontWeight.w600,
        height: 1.25,
      ),
      bodyLarge: style(size: AppType.body),
      bodyMedium: style(size: AppType.bodySm),
      bodySmall: style(
        size: AppType.caption,
        height: 1.4,
      ).copyWith(color: colors.muted),
      labelLarge: style(
        size: AppType.body,
        weight: FontWeight.w600,
        height: 1.2,
      ),
    ),
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (context) => const SbDirectionIcon(back: true),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: colors.bone,
      foregroundColor: colors.text,
      surfaceTintColor: const Color(0x00000000),
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: style(
        size: AppType.title,
        display: true,
        weight: FontWeight.w600,
      ),
    ),
    cardTheme: CardThemeData(
      color: colors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: colors.brass.withValues(alpha: 0.28)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: const Color(0x00000000),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sheet),
        side: BorderSide(color: colors.brass.withValues(alpha: 0.28)),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: const Color(0x00000000),
      dragHandleColor: colors.gold,
      dragHandleSize: const Size(AppSpace.lg, 4),
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surface,
      contentPadding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpace.sm,
        vertical: AppSpace.sm,
      ),
      border: fieldBorder,
      enabledBorder: fieldBorder,
      focusedBorder: fieldBorder.copyWith(
        borderSide: BorderSide(color: colors.brass, width: 1.5),
      ),
      errorBorder: fieldBorder.copyWith(
        borderSide: BorderSide(color: colors.clay),
      ),
      focusedErrorBorder: fieldBorder.copyWith(
        borderSide: BorderSide(color: colors.clay, width: 1.5),
      ),
      hintStyle: TextStyle(color: colors.muted),
      labelStyle: TextStyle(color: colors.muted),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.brass;
        return colors.surface;
      }),
      checkColor: WidgetStateProperty.all(colors.ink),
      side: BorderSide(color: colors.mist, width: 1.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpace.xs / 2),
      ),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.brass;
        return colors.mist;
      }),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colors.text;
        }
        return colors.mist;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.brass;
        return colors.mist.withValues(alpha: 0.55);
      }),
      trackOutlineColor: WidgetStateProperty.all(colors.mist),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: const Color(0x00000000),
      headerBackgroundColor: colors.brass,
      headerForegroundColor: colors.ink,
      dayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.ink;
        return colors.text;
      }),
      dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.brass;
        return null;
      }),
      todayForegroundColor: WidgetStateProperty.all(colors.brass),
      todayBorder: BorderSide(color: colors.gold),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sheet),
      ),
    ),
    badgeTheme: BadgeThemeData(
      backgroundColor: colors.gold,
      textColor: colors.ink,
    ),
    dividerTheme: DividerThemeData(color: colors.mist, thickness: 1),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: colors.brass),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colors.brass,
      foregroundColor: colors.ink,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 1,
    ),
    hintColor: colors.muted,
    dividerColor: colors.mist,
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
      },
    ),
  );
}
