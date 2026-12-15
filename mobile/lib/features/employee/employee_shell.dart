import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/navigation_chrome.dart';
import '../../core/widgets/sb_pill_nav.dart';
import '../chat/conversations.dart';
import '../chat/conversations_screen.dart';
import 'availability_screen.dart';
import 'calendar_screen.dart';
import 'profile_screen.dart';
import 'today_screen.dart';
import 'walk_in_sheet.dart';

class EmployeeShell extends ConsumerStatefulWidget {
  const EmployeeShell({super.key});

  @override
  ConsumerState<EmployeeShell> createState() => _EmployeeShellState();
}

class _EmployeeShellState extends ConsumerState<EmployeeShell> {
  var _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unread = ref.watch(unreadChatCountProvider);
    return RoleRootScope(
      confirmLeave: true,
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: const [
            TodayScreen(),
            CalendarScreen(),
            ConversationsScreen(),
            AvailabilityScreen(),
            ProfileScreen(),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => showWalkInSheet(context, ref),
          tooltip: l10n.walkIn,
          child: const Icon(Icons.add_rounded),
        ),
        bottomNavigationBar: SbPillNav(
          index: _index,
          onChanged: (value) => setState(() => _index = value),
          items: [
            SbNavItem(icon: Icons.today_rounded, label: l10n.navToday),
            SbNavItem(
              icon: Icons.calendar_month_rounded,
              label: l10n.navCalendar,
            ),
            SbNavItem(
              icon: Icons.forum_rounded,
              label: l10n.navMessages,
              badge: unread,
            ),
            SbNavItem(
              icon: Icons.schedule_rounded,
              label: l10n.navAvailability,
            ),
            SbNavItem(icon: Icons.person_rounded, label: l10n.navProfile),
          ],
        ),
      ),
    );
  }
}

class StaffPage extends StatelessWidget {
  const StaffPage({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppLayout.contentMax),
        child: child,
      ),
    );
  }
}
