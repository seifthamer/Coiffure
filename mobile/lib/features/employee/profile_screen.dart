import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phone_input/phone_input_package.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/logout_dialog.dart';
import '../../core/widgets/sb_refresh.dart';
import '../../core/widgets/navigation_chrome.dart';
import '../../core/widgets/sb_button.dart';
import '../../core/widgets/sb_phone_field.dart';
import '../../core/widgets/sb_text_field.dart';
import '../../core/widgets/sb_toast.dart';
import '../auth/auth_controller.dart';
import '../auth/auth_repository.dart';
import '../auth/profile_photo.dart';
import '../staff/staff_actions.dart';
import 'employee_repository.dart';
import 'employee_shell.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final TextEditingController _name;
  late final PhoneController _phone;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authControllerProvider).user;
    _name = TextEditingController(text: user?.fullName ?? '');
    _phone = PhoneController(phoneNumberFrom(user?.phone));
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authControllerProvider).user;
    final salons = ref.watch(salonsProvider);
    return Scaffold(
      appBar: StaffAppBar(title: l10n.navProfile),
      body: StaffPage(
        child: SbRefresh(
          onRefresh: () async {
            await holdRefresh(ref.refresh(salonsProvider.future));
            await ref.read(authControllerProvider.notifier).restore();
          },
          child: ListView(
            physics: sbRefreshPhysics,
            padding: const EdgeInsetsDirectional.all(AppSpace.sm),
            children: [
              Center(
                child: ProfilePhotoButton(
                  name: user?.fullName ?? '',
                  avatarUrl: user?.avatarUrl,
                  onTap: () => takeProfilePhoto(context, ref),
                ),
              ),
              const SizedBox(height: AppSpace.md),
              SbTextField(controller: _name, label: l10n.fullNameLabel),
              const SizedBox(height: AppSpace.sm),
              SbPhoneField(controller: _phone, label: l10n.phoneLabel),
              const SizedBox(height: AppSpace.sm),
              SbButton(label: l10n.save, loading: _saving, onPressed: _save),
              const SizedBox(height: AppSpace.md),
              Text(
                l10n.profileLocations,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              salons.when(
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
                data: (items) {
                  final mine = items.where(
                    (salon) => user?.locationIds.contains(salon.id) ?? false,
                  );
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final salon in mine)
                        Text(
                          '${salon.name} · ${salon.city}',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpace.md),
              SbButton(
                label: l10n.openSettings,
                variant: SbButtonVariant.secondary,
                onPressed: () => context.push('/settings'),
              ),
              const SizedBox(height: AppSpace.sm),
              SbButton(
                label: l10n.logout,
                variant: SbButtonVariant.ghost,
                onPressed: () async {
                  final ok = await confirmLogout(context);
                  if (!ok || !context.mounted) return;
                  await ref.read(authControllerProvider.notifier).logout();
                  if (!context.mounted) return;
                  context.go('/');
                },
              ),
              const SizedBox(height: AppSpace.lg),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final phone = tunisiaPhone(_phone.value);
    if (_name.text.trim().length < 2 || phone == null) {
      showSbToast(context, l10n.errorValidation, kind: SbToastKind.warning);
      return;
    }
    setState(() => _saving = true);
    try {
      final user = await ref
          .read(employeeRepositoryProvider)
          .updateProfile(fullName: _name.text.trim(), phone: phone);
      await ref.read(authControllerProvider.notifier).replaceUser(user);
      buzz();
      if (!mounted) return;
      showSbToast(context, l10n.saved, kind: SbToastKind.success);
    } on ApiException catch (error) {
      if (!mounted) return;
      showSbToast(context, apiErrorText(l10n, error), kind: SbToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
