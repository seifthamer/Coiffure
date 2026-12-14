import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:phone_input/phone_input_package.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/dio_client.dart';
import '../../core/models/user_profile.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/logout_dialog.dart';
import '../../core/widgets/sb_refresh.dart';
import '../../core/widgets/navigation_chrome.dart';
import '../../core/widgets/sb_direction_icon.dart';
import '../../core/widgets/role_badge.dart';
import '../../core/widgets/sb_button.dart';
import '../../core/widgets/sb_card.dart';
import '../../core/widgets/sb_phone_field.dart';
import '../../core/widgets/sb_prompt.dart';
import '../../core/widgets/sb_text_field.dart';
import '../../core/widgets/sb_toast.dart';
import '../admin/admin_tab.dart';
import '../auth/auth_controller.dart';
import '../auth/auth_repository.dart';
import '../auth/social_sign_in.dart';
import '../employee/employee_repository.dart';
import '../staff/staff_actions.dart';
import 'legal_screen.dart';
import 'preferences_panel.dart';

final appVersionProvider = FutureProvider<String>((ref) async {
  try {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  } catch (_) {
    return '1.0.0';
  }
});

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({this.embedded = false, super.key});

  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authControllerProvider).user;
    final clientAccount = user?.role == 'client';
    final role = roleFrom(user?.role);
    final version = ref.watch(appVersionProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
        automaticallyImplyLeading: !embedded,
        leading: embedded
            ? null
            : IconButton(
                tooltip: l10n.backToHub,
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/');
                  }
                },
                icon: const SbDirectionIcon(back: true),
                constraints: const BoxConstraints(
                  minWidth: AppLayout.minTarget,
                  minHeight: AppLayout.minTarget,
                ),
              ),
      ),
      body: ResponsiveCenter(
        child: SbRefresh(
          onRefresh: () async {
            await holdRefresh(ref.refresh(salonsProvider.future));
            await holdRefresh(ref.refresh(appVersionProvider.future));
            if (ref.read(authControllerProvider).user != null) {
              await ref.read(authControllerProvider.notifier).restore();
            }
          },
          child: SingleChildScrollView(
            physics: sbRefreshPhysics,
            padding: const EdgeInsetsDirectional.all(AppSpace.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SbCard(
                  razorCut: true,
                  stripe: true,
                  child: Row(
                    children: [
                      _Initials(name: user?.fullName ?? l10n.appTitle),
                      const SizedBox(width: AppSpace.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.fullName ?? l10n.appTitle,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              user == null
                                  ? l10n.bookHint
                                  : (user.email.isNotEmpty
                                        ? user.email
                                        : user.phone),
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            if (user != null) ...[
                              const SizedBox(height: AppSpace.xs),
                              RoleBadge(role: role),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (user != null && !clientAccount) ...[
                  const SizedBox(height: AppSpace.xs),
                  SbButton(
                    label: l10n.editProfile,
                    variant: SbButtonVariant.secondary,
                    onPressed: () => _editProfile(context, ref, user),
                  ),
                ],
                const SocialSignIn(),
                const SizedBox(height: AppSpace.md),
                const PreferencesPanel(),
                if (user != null && !clientAccount) ...[
                  const SizedBox(height: AppSpace.md),
                  _SectionTitle(l10n.accountTitle),
                  SbCard(
                    child: Column(
                      children: [
                        _Tile(
                          icon: Icons.lock_rounded,
                          title: l10n.changePassword,
                          subtitle: l10n.comingSoonRow,
                        ),
                        _Tile(
                          icon: Icons.storefront_rounded,
                          title: l10n.mySalons,
                          subtitle: _salonNames(ref, user),
                        ),
                        _Tile(
                          icon: Icons.notifications_rounded,
                          title: l10n.notificationsLabel,
                          subtitle: l10n.comingSoonRow,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpace.md),
                _SectionTitle(l10n.accessTitle),
                SbCard(
                  child: Column(
                    children: [
                      if (embedded && user == null)
                        _Tile(
                          icon: Icons.content_cut_rounded,
                          title: l10n.staffArea,
                          subtitle: l10n.staffHint,
                          onTap: () => context.go('/'),
                        )
                      else
                        _Tile(
                          icon: Icons.swap_horiz_rounded,
                          title: l10n.switchProfile,
                          subtitle: l10n.goHome,
                          onTap: () => confirmSwitchProfile(context, ref),
                        ),
                      if (!embedded && user == null)
                        _Tile(
                          icon: Icons.event_available_rounded,
                          title: l10n.roleClient,
                          subtitle: l10n.roleClientHint,
                          onTap: () => context.push('/client/join'),
                        ),
                      if (user != null)
                        _Tile(
                          icon: Icons.logout_rounded,
                          title: l10n.logout,
                          danger: true,
                          onTap: () => _logout(context, ref),
                        ),
                    ],
                  ),
                ),
                if (user?.role == 'admin') ...[
                  const SizedBox(height: AppSpace.md),
                  _SectionTitle(l10n.adminShortcuts),
                  SbCard(
                    child: Column(
                      children: [
                        _Tile(
                          icon: Icons.content_cut_rounded,
                          title: l10n.servicesAdmin,
                          onTap: () => _adminTab(context, ref, 3),
                        ),
                        _Tile(
                          icon: Icons.store_rounded,
                          title: l10n.salonsAdmin,
                          onTap: () => _adminTab(context, ref, 3),
                        ),
                        _Tile(
                          icon: Icons.groups_rounded,
                          title: l10n.navTeam,
                          onTap: () => _adminTab(context, ref, 2),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpace.md),
                _SectionTitle(l10n.aboutTitle),
                SbCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.aboutBody,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        '${l10n.versionLabel} ${version.maybeWhen(data: (value) => value, orElse: () => '1.0.0')}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      if (isDemoBuild) ...[
                        const SizedBox(height: AppSpace.xs),
                        Text(
                          l10n.demoVersionLabel,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: context.colors.brass),
                        ),
                      ],
                      _Tile(
                        icon: Icons.call_rounded,
                        title: l10n.contactSalon,
                        onTap: () => _contact(context, ref),
                      ),
                      _Tile(
                        icon: Icons.privacy_tip_rounded,
                        title: l10n.privacy,
                        onTap: () => _openLegal(context, LegalKind.privacy),
                      ),
                      _Tile(
                        icon: Icons.article_rounded,
                        title: l10n.terms,
                        onTap: () => _openLegal(context, LegalKind.terms),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.md),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _salonNames(WidgetRef ref, UserProfile user) {
    final salons = ref.watch(salonsProvider).asData?.value ?? const [];
    final names = salons
        .where((salon) => user.locationIds.contains(salon.id))
        .map((salon) => salon.name)
        .toList();
    if (names.isEmpty) return user.locationIds.length.toString();
    return names.join(', ');
  }

  void _adminTab(BuildContext context, WidgetRef ref, int index) {
    ref.read(adminTabProvider.notifier).state = index;
    context.go('/admin');
  }

  void _openLegal(BuildContext context, LegalKind kind) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => LegalScreen(kind: kind)));
  }

  Future<void> _contact(BuildContext context, WidgetRef ref) async {
    final salons = ref.read(salonsProvider).asData?.value ?? const [];
    if (salons.isEmpty) {
      ref.invalidate(salonsProvider);
      return;
    }
    final salon = salons.first;
    if (salon.phone.isEmpty || !context.mounted) return;
    await callPhone(salon.phone);
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final confirmed = await confirmLogout(context);
    if (confirmed != true || !context.mounted) return;
    await ref.read(authControllerProvider.notifier).logout();
    if (!context.mounted) return;
    context.go('/');
  }

  Future<void> _editProfile(
    BuildContext context,
    WidgetRef ref,
    UserProfile user,
  ) async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController(text: user.fullName);
    final phone = PhoneController(phoneNumberFrom(user.phone));
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => SbPrompt(
        icon: Icons.person_rounded,
        title: l10n.editProfile,
        confirmLabel: l10n.save,
        cancelLabel: l10n.cancel,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SbTextField(controller: name, label: l10n.fullNameLabel),
            const SizedBox(height: AppSpace.sm),
            SbPhoneField(controller: phone, label: l10n.phoneLabel),
          ],
        ),
      ),
    );
    if (saved != true || !context.mounted) {
      name.dispose();
      phone.dispose();
      return;
    }
    final savedPhone = tunisiaPhone(phone.value);
    if (nameError(name.text, l10n) != null || savedPhone == null) {
      showSbToast(context, l10n.errorValidation, kind: SbToastKind.warning);
      name.dispose();
      phone.dispose();
      return;
    }
    try {
      final updated = await ref
          .read(employeeRepositoryProvider)
          .updateProfile(fullName: name.text.trim(), phone: savedPhone);
      await ref.read(authControllerProvider.notifier).replaceUser(updated);
      if (context.mounted) {
        showSbToast(context, l10n.saved, kind: SbToastKind.success);
      }
    } on ApiException catch (error) {
      if (context.mounted) {
        showSbToast(
          context,
          apiErrorText(l10n, error),
          kind: SbToastKind.error,
        );
      }
    }
    name.dispose();
    phone.dispose();
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    final letters = parts.isEmpty
        ? '·'
        : parts.length == 1
        ? parts.first.characters.first
        : '${parts.first.characters.first}${parts.last.characters.first}';
    return Container(
      width: AppLayout.minTarget,
      height: AppLayout.minTarget,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: colors.brass, width: 2),
        color: colors.brass.withValues(alpha: 0.16),
      ),
      child: Text(
        letters.toUpperCase(),
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(color: colors.brass),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpace.xs),
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tint = danger ? colors.clay : colors.brass;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minVerticalPadding: AppSpace.xs,
      leading: Container(
        width: AppLayout.minTarget,
        height: AppLayout.minTarget,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: tint.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
        child: Icon(icon, color: tint),
      ),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      onTap: onTap,
    );
  }
}
