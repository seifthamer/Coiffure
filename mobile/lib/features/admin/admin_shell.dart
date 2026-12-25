import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/tunis_time.dart';
import '../../core/widgets/navigation_chrome.dart';
import '../../core/widgets/sb_pill_nav.dart';
import '../chat/conversations.dart';
import '../chat/conversations_screen.dart';
import '../employee/employee_repository.dart';
import 'admin_dock.dart';
import 'admin_repository.dart';
import 'admin_settings_screen.dart';
import 'admin_tab.dart';
import 'bookings_screen.dart';
import 'dashboard_screen.dart';
import 'team_screen.dart';

class AdminShell extends ConsumerWidget {
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final index = ref.watch(adminTabProvider).clamp(0, 4);
    final unread = ref.watch(unreadChatCountProvider);
    final today = isoDate(tunisToday());
    final pending =
        ref.watch(teamProvider('pending')).asData?.value.length ?? 0;
    final openBookings =
        ref
            .watch(
              adminBookingsProvider(BookingsQuery(from: today, to: today)),
            )
            .asData
            ?.value
            .where((booking) => booking.status == 'confirmed')
            .length ??
        0;
    final inset = MediaQuery.paddingOf(context).bottom;
    final clearance = AdminDock.extent(context) + inset + AppSpace.sm;
    return RoleRootScope(
      confirmLeave: true,
      child: Scaffold(
        body: Stack(
          children: [
            Padding(
              padding: EdgeInsetsDirectional.only(bottom: clearance),
              child: IndexedStack(
                index: index,
                children: const [
                  DashboardScreen(),
                  AdminBookingsScreen(),
                  ConversationsScreen(),
                  TeamScreen(),
                  AdminSettingsScreen(),
                ],
              ),
            ),
            PositionedDirectional(
              start: AppSpace.sm,
              end: AppSpace.sm,
              bottom: inset + AppSpace.xs,
              child: AdminDock(
                index: index,
                onChanged: (value) =>
                    ref.read(adminTabProvider.notifier).state = value,
                items: [
                  SbNavItem(
                    icon: Icons.insights_rounded,
                    label: l10n.navDashShort,
                  ),
                  SbNavItem(
                    icon: Icons.event_note_rounded,
                    label: l10n.navBookShort,
                    badge: openBookings,
                  ),
                  SbNavItem(
                    icon: Icons.forum_rounded,
                    label: l10n.navMessages,
                    badge: unread,
                  ),
                  SbNavItem(
                    icon: Icons.groups_rounded,
                    label: l10n.navTeamShort,
                    badge: pending,
                  ),
                  SbNavItem(icon: Icons.tune_rounded, label: l10n.navSetShort),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
