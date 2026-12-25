import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/brand_logo.dart';
import '../../core/widgets/navigation_chrome.dart';
import '../../core/widgets/sb_card.dart';
import '../../core/widgets/sb_direction_icon.dart';
import '../../core/widgets/sb_toast.dart';
import '../auth/auth_controller.dart';
import '../settings/preferences.dart';

class EntryScreen extends ConsumerWidget {
  const EntryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final last = ref.watch(lastRoleProvider);
    return ExitGuard(
      child: Scaffold(
        body: ResponsiveCenter(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => context.push('/settings'),
                            tooltip: l10n.openSettings,
                            icon: const Icon(Icons.tune_rounded),
                            constraints: const BoxConstraints(
                              minWidth: AppLayout.minTarget,
                              minHeight: AppLayout.minTarget,
                            ),
                          ),
                          const Spacer(),
                          const LanguageMenu(),
                        ],
                      ),
                      const SizedBox(height: AppSpace.md),
                      const _BrandMark(),
                      const SizedBox(height: AppSpace.lg),
                      _RoleCard(
                        icon: Icons.spa_rounded,
                        title: l10n.roleClient,
                        hint: l10n.roleClientHint,
                        badge: last == 'client' ? l10n.lastAccess : null,
                        featured: true,
                        onTap: () => _open(context, ref, 'client'),
                      ),
                      const SizedBox(height: AppSpace.md),
                      Text(
                        l10n.staffArea,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpace.xs),
                      _RoleCard(
                        icon: Icons.content_cut_rounded,
                        title: l10n.roleEmployee,
                        hint: l10n.roleEmployeeHint,
                        badge: last == 'employee' ? l10n.lastAccess : null,
                        onTap: () => _open(context, ref, 'employee'),
                      ),
                      const SizedBox(height: AppSpace.sm),
                      _RoleCard(
                        icon: Icons.admin_panel_settings_rounded,
                        title: l10n.roleAdmin,
                        hint: l10n.roleAdminHint,
                        badge: last == 'admin' ? l10n.lastAccess : null,
                        onTap: () => _open(context, ref, 'admin'),
                      ),
                      const SizedBox(height: AppSpace.lg),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref, String wanted) async {
    final l10n = AppLocalizations.of(context);
    final auth = ref.read(authControllerProvider);
    if (wanted == 'client') {
      await ref.read(lastRoleProvider.notifier).remember('client');
      if (!context.mounted) return;
      if (auth.user?.role == 'client') {
        context.go('/client');
        return;
      }
      final joined = await context.push<bool>('/client/join');
      if (!context.mounted) return;
      if (joined == true ||
          ref.read(authControllerProvider).user?.role == 'client') {
        context.go('/client');
      }
      return;
    }
    if (!auth.isAuthenticated || auth.user?.role == 'client') {
      ref.read(staffDoorProvider.notifier).select(wanted);
      if (context.mounted) context.push('/login');
      return;
    }
    final role = auth.user?.role == 'admin' ? 'admin' : 'employee';
    if (role != wanted && context.mounted) {
      showSbToast(context, l10n.roleMismatch, kind: SbToastKind.warning);
    }
    await ref.read(lastRoleProvider.notifier).remember(role);
    if (!context.mounted) return;
    context.go(role == 'admin' ? '/admin' : '/employee');
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        BrandLogo(size: 148, semanticLabel: l10n.logoLabel),
        const SizedBox(height: AppSpace.sm),
        Text(
          l10n.appTitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ],
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.hint,
    required this.onTap,
    this.badge,
    this.featured = false,
  });

  final IconData icon;
  final String title;
  final String hint;
  final String? badge;
  final bool featured;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SbCard(
      semanticLabel: title,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: AppLayout.minTarget,
            height: AppLayout.minTarget,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: featured ? AppPalette.goldGradient : null,
              color: featured
                  ? null
                  : colors.brass.withValues(alpha: 0.14),
              shape: BoxShape.circle,
              border: featured
                  ? null
                  : Border.all(color: colors.gold.withValues(alpha: 0.8)),
            ),
            child: Icon(icon, color: featured ? colors.ink : colors.brass),
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                Text(hint, style: Theme.of(context).textTheme.bodyMedium),
                if (badge != null)
                  Text(
                    badge!,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: colors.brass),
                  ),
              ],
            ),
          ),
          SbDirectionIcon(color: colors.brass),
        ],
      ),
    );
  }
}
