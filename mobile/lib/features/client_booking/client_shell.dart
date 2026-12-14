import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/widgets/navigation_chrome.dart';
import '../../core/widgets/sb_pill_nav.dart';
import '../settings/settings_screen.dart';
import 'client_history_screen.dart';
import 'client_home_screen.dart';

class ClientShell extends ConsumerWidget {
  const ClientShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final index = ref.watch(clientTabProvider).clamp(0, 2);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (index != 0) {
          ref.read(clientTabProvider.notifier).state = 0;
          return;
        }
        confirmAppExit(context);
      },
      child: Scaffold(
        body: IndexedStack(
          index: index,
          children: const [
            ClientHomeScreen(),
            ClientHistoryScreen(),
            SettingsScreen(embedded: true),
          ],
        ),
        bottomNavigationBar: SbPillNav(
          index: index,
          onChanged: (value) =>
              ref.read(clientTabProvider.notifier).state = value,
          items: [
            SbNavItem(icon: Icons.home_rounded, label: l10n.navHome),
            SbNavItem(icon: Icons.history_rounded, label: l10n.navHistory),
            SbNavItem(icon: Icons.settings_rounded, label: l10n.settingsTitle),
          ],
        ),
      ),
    );
  }
}
