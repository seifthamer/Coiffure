import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/responsive.dart';

enum HomeRole { client, employee, admin }

class RoleHomeScreen extends StatelessWidget {
  const RoleHomeScreen({required this.role, super.key});

  final HomeRole role;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = switch (role) {
      HomeRole.client => l10n.clientHomeTitle,
      HomeRole.employee => l10n.employeeHomeTitle,
      HomeRole.admin => l10n.adminHomeTitle,
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            onPressed: () => context.push('/settings'),
            tooltip: l10n.openSettings,
            icon: const Icon(Icons.tune),
            constraints: const BoxConstraints(
              minWidth: AppLayout.minTarget,
              minHeight: AppLayout.minTarget,
            ),
          ),
        ],
      ),
      body: ResponsiveCenter(
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: Text(
            l10n.comingSoon,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ),
    );
  }
}
