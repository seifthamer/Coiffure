import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/generated/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../../features/auth/auth_controller.dart';
import 'sb_direction_icon.dart';
import 'sb_prompt.dart';

Future<bool> confirmSwitchProfile(BuildContext context, WidgetRef ref) async {
  final role = ref.read(authControllerProvider).user?.role;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => SwitchProfileDialog(role: role),
  );
  if (confirmed != true || !context.mounted) return false;
  if (ref.read(authControllerProvider).isAuthenticated) {
    await ref.read(authControllerProvider.notifier).logout();
  }
  if (!context.mounted) return false;
  context.go('/');
  return true;
}

class SwitchProfileDialog extends StatelessWidget {
  const SwitchProfileDialog({this.role, super.key});

  final String? role;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final label = switch (role) {
      'client' => l10n.roleClient,
      'employee' => l10n.roleEmployee,
      'admin' => l10n.roleAdmin,
      _ => null,
    };
    final icon = switch (role) {
      'client' => Icons.spa_rounded,
      'employee' => Icons.content_cut_rounded,
      'admin' => Icons.admin_panel_settings_rounded,
      _ => null,
    };
    return SbPrompt(
      icon: Icons.swap_horiz_rounded,
      title: l10n.switchProfileTitle,
      body: l10n.switchProfileBody,
      confirmLabel: l10n.switchProfile,
      cancelLabel: l10n.cancel,
      child: label == null || icon == null
          ? null
          : DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.brass.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.control),
                  border: Border.all(
                    color: colors.brass.withValues(alpha: 0.45),
                  ),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppLayout.buttonHeight,
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpace.sm,
                      vertical: AppSpace.xs,
                    ),
                    child: Row(
                      children: [
                        Icon(icon, color: colors.brass),
                        const SizedBox(width: AppSpace.sm),
                        Expanded(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
    );
  }
}

class SwitchProfileButton extends ConsumerWidget {
  const SwitchProfileButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      tooltip: l10n.switchProfile,
      onPressed: () => confirmSwitchProfile(context, ref),
      icon: const Icon(Icons.swap_horiz_rounded),
      constraints: const BoxConstraints(
        minWidth: AppLayout.minTarget,
        minHeight: AppLayout.minTarget,
      ),
    );
  }
}

class BackToHubButton extends StatelessWidget {
  const BackToHubButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextButton.icon(
      onPressed: () => context.go('/'),
      style: TextButton.styleFrom(
        minimumSize: const Size(AppLayout.minTarget, AppLayout.minTarget),
      ),
      icon: const SbDirectionIcon(back: true),
      label: Text(l10n.backToHub),
    );
  }
}

class StaffAppBar extends StatelessWidget implements PreferredSizeWidget {
  const StaffAppBar({required this.title, this.actions, super.key});

  final String title;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      leading: const SwitchProfileButton(),
      actions: actions,
    );
  }
}

class RoleRootScope extends ConsumerWidget {
  const RoleRootScope({
    required this.child,
    this.confirmLeave = false,
    super.key,
  });

  final Widget child;
  final bool confirmLeave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (confirmLeave) {
          confirmSwitchProfile(context, ref);
          return;
        }
        context.go('/');
      },
      child: child,
    );
  }
}

Future<void> confirmAppExit(BuildContext context) async {
  if (Theme.of(context).platform != TargetPlatform.android) return;
  final l10n = AppLocalizations.of(context);
  final exit = await showDialog<bool>(
    context: context,
    builder: (context) => SbPrompt(
      icon: Icons.exit_to_app_rounded,
      title: l10n.exitTitle,
      body: l10n.exitBody,
      confirmLabel: l10n.exitAction,
      cancelLabel: l10n.cancel,
      tone: SbPromptTone.clay,
    ),
  );
  if (exit == true) SystemNavigator.pop();
}

class ExitGuard extends StatelessWidget {
  const ExitGuard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        confirmAppExit(context);
      },
      child: child,
    );
  }
}
