import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phone_input/phone_input_package.dart';

import 'core/motion/haptics.dart';
import 'core/l10n/generated/app_localizations.dart';
import 'core/network/dio_client.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/server_status_screens.dart';
import 'features/chat/chat_notifications.dart';
import 'features/settings/preferences.dart';
import 'router/app_router.dart';

class SuperBarberApp extends ConsumerWidget {
  const SuperBarberApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final textScale = ref.watch(textScaleProvider);
    HapticsGate.enabled = ref.watch(hapticsProvider);
    final arabic = locale.languageCode == 'ar';
    final light = buildAppTheme(
      colors: AppColors.light,
      brightness: Brightness.light,
      arabic: arabic,
    );
    final dark = buildAppTheme(
      colors: AppColors.dark,
      brightness: Brightness.dark,
      arabic: arabic,
    );
    Widget scale(BuildContext context, Widget? child) {
      return MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child ?? const SizedBox.shrink(),
      );
    }
    if (resolveApiBaseUrl() == null) {
      return MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          PhoneFieldLocalization.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: light,
        darkTheme: dark,
        themeMode: themeMode,
        builder: scale,
        home: const ApiConfigErrorScreen(),
      );
    }
    final router = ref.watch(appRouterProvider);
    ref.watch(chatNotificationsProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        PhoneFieldLocalization.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: light,
      darkTheme: dark,
      themeMode: themeMode,
      builder: scale,
      routerConfig: router,
    );
  }
}
