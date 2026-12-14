import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

enum AppRole { client, guest, employee, admin }

AppRole roleFrom(String? role) {
  return switch (role) {
    'admin' => AppRole.admin,
    'employee' => AppRole.employee,
    'client' => AppRole.client,
    _ => AppRole.guest,
  };
}

class RoleBadge extends StatelessWidget {
  const RoleBadge({required this.role, super.key});

  final AppRole role;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final label = switch (role) {
      AppRole.client => l10n.roleClient,
      AppRole.guest => l10n.roleClient,
      AppRole.employee => l10n.roleEmployee,
      AppRole.admin => l10n.roleAdmin,
    };
    final background = switch (role) {
      AppRole.client || AppRole.guest => colors.brass,
      AppRole.employee => colors.moss.withValues(alpha: 0.16),
      AppRole.admin => colors.gold.withValues(alpha: 0.2),
    };
    final foreground = switch (role) {
      AppRole.client || AppRole.guest => colors.ink,
      AppRole.employee => colors.moss,
      AppRole.admin => colors.text,
    };
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpace.sm,
        vertical: AppSpace.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        border: role == AppRole.admin
            ? Border.all(color: colors.gold.withValues(alpha: 0.7))
            : null,
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: foreground),
      ),
    );
  }
}
