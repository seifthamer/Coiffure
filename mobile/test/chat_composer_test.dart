import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:super_barber/core/l10n/generated/app_localizations.dart';
import 'package:super_barber/core/theme/app_colors.dart';
import 'package:super_barber/core/theme/app_theme.dart';
import 'package:super_barber/features/chat/chat_composer.dart';

/// The emoji picker must find the app's MaterialLocalizations: version 5 of
/// emoji_picker_flutter used its own copy of Material and crashed here.
void main() {
  for (final lang in ['fr', 'en', 'ar']) {
    testWidgets('emoji picker opens ($lang)', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final input = TextEditingController();
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(lang),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: buildAppTheme(
            colors: AppColors.light,
            brightness: Brightness.light,
            arabic: lang == 'ar',
          ),
          home: Scaffold(
            body: Column(
              children: [
                const Expanded(child: SizedBox()),
                ChatComposer(
                  controller: input,
                  sending: false,
                  onSendText: () {},
                  onSendVoice: (_) async {},
                  onPickDocument: () {},
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.emoji_emotions_outlined));
      await tester.pump();
      for (var i = 0; i < 20 && find.byType(TabBar).evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.takeException(), isNull);
      expect(find.byType(TabBar), findsOneWidget);
    });
  }
}
