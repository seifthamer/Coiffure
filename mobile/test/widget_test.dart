import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:super_barber/core/l10n/generated/app_localizations.dart';
import 'package:super_barber/core/network/dio_client.dart';
import 'package:super_barber/core/theme/app_colors.dart';
import 'package:super_barber/core/theme/app_theme.dart';
import 'package:super_barber/core/theme/razor_cut_shape.dart';
import 'package:super_barber/core/theme/ticket_chip_shape.dart';
import 'package:super_barber/features/auth/login_screen.dart';
import 'package:super_barber/features/auth/pending_screen.dart';
import 'package:super_barber/features/client_booking/client_home_screen.dart';
import 'package:super_barber/features/entry/entry_screen.dart';
import 'package:super_barber/core/widgets/sb_pill_nav.dart';
import 'package:super_barber/features/settings/settings_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ticket chip and razor cut build a path', () {
    const ticket = TicketChipShape();
    const razor = RazorCutShape();
    const rect = Rect.fromLTWH(0, 0, 120, 48);
    expect(ticket.getOuterPath(rect).getBounds().width, greaterThan(0));
    expect(
      razor
          .getOuterPath(rect, textDirection: TextDirection.ltr)
          .getBounds()
          .height,
      greaterThan(0),
    );
    expect(
      razor
          .getOuterPath(rect, textDirection: TextDirection.rtl)
          .getBounds()
          .width,
      greaterThan(0),
    );
  });

  testWidgets('entry, login, pending, and settings hold at text scale 1.3', (
    tester,
  ) async {
    await _pump(
      tester,
      const EntryScreen(),
      locale: const Locale('fr'),
      width: 390,
    );
    expect(find.text('Client'), findsOneWidget);

    await _pump(
      tester,
      const EntryScreen(),
      locale: const Locale('ar'),
      width: 390,
    );
    expect(find.text('زبون'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('زبون'))),
      TextDirection.rtl,
    );

    await _pump(
      tester,
      const EntryScreen(),
      locale: const Locale('en'),
      width: 390,
    );
    expect(find.text('Staff area'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('Staff area'))),
      TextDirection.ltr,
    );

    await _pump(
      tester,
      const EntryScreen(),
      locale: const Locale('fr'),
      width: 800,
      dark: true,
    );
    expect(find.text('Espace équipe'), findsOneWidget);

    await _pump(
      tester,
      const LoginScreen(),
      locale: const Locale('fr'),
      width: 390,
    );
    expect(find.text('Se connecter'), findsOneWidget);

    await _pump(
      tester,
      const PendingScreen(),
      locale: const Locale('ar'),
      width: 390,
    );
    expect(find.text('في انتظار الموافقة'), findsWidgets);

    await _pump(
      tester,
      const SettingsScreen(),
      locale: const Locale('fr'),
      width: 390,
    );
    expect(find.text('Clair'), findsOneWidget);
    expect(find.text('Crafted by Seif Th'), findsNothing);
    expect(tester.takeException(), isNull);

    await _pump(
      tester,
      const ClientHomeScreen(),
      locale: const Locale('fr'),
      width: 390,
    );
    expect(find.text('Halim Beauty Center'), findsWidgets);
    expect(tester.takeException(), isNull);

    await _pump(
      tester,
      const ClientHomeScreen(),
      locale: const Locale('ar'),
      width: 800,
      dark: true,
    );
    expect(find.text('Halim Beauty Center'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pill nav spreads destinations across the bar', (tester) async {
    const items = [
      SbNavItem(icon: Icons.home_rounded, label: 'Accueil'),
      SbNavItem(icon: Icons.history_rounded, label: 'Historique'),
      SbNavItem(icon: Icons.forum_rounded, label: 'Messages'),
      SbNavItem(icon: Icons.settings_rounded, label: 'Réglages'),
    ];
    await _pumpNav(tester, width: 390, items: items);
    final home = tester.getCenter(find.text('Accueil'));
    final settings = tester.getCenter(find.byIcon(Icons.settings_rounded));
    expect(settings.dx, greaterThan(home.dx + 160));
    expect(settings.dx, greaterThan(280));

    await _pumpNav(tester, width: 800, items: items);
    expect(find.text('Historique'), findsOneWidget);
    expect(find.text('Messages'), findsOneWidget);
    expect(find.text('Réglages'), findsOneWidget);
    final wideSettings = tester.getCenter(find.text('Réglages'));
    expect(wideSettings.dx, greaterThan(600));
  });
}

Future<void> _pumpNav(
  WidgetTester tester, {
  required double width,
  required List<SbNavItem> items,
}) async {
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        bottomNavigationBar: SbPillNav(
          index: 0,
          onChanged: (_) {},
          items: items,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  required Locale locale,
  required double width,
  bool dark = false,
}) async {
  SharedPreferences.setMockInitialValues({
    'locale': locale.languageCode,
    'theme': dark ? 'dark' : 'light',
  });
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final arabic = locale.languageCode == 'ar';
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: buildAppTheme(
          colors: AppColors.light,
          brightness: Brightness.light,
          arabic: arabic,
        ),
        darkTheme: buildAppTheme(
          colors: AppColors.dark,
          brightness: Brightness.dark,
          arabic: arabic,
        ),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: home,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1000));
}
