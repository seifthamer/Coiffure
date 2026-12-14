import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phone_input/phone_input_package.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/models/salon.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/navigation_chrome.dart';
import '../../core/widgets/sb_button.dart';
import '../../core/widgets/sb_chip.dart';
import '../../core/widgets/sb_phone_field.dart';
import '../../core/widgets/sb_text_field.dart';
import '../../core/widgets/shimmer.dart';
import 'auth_controller.dart';
import 'auth_repository.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = PhoneController(null);
  final _password = TextEditingController();
  final _selected = <String>{};
  String? _nameError;
  String? _emailError;
  String? _phoneError;
  String? _passwordError;
  String? _salonError;
  String? _formError;
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final nameErrorText = nameError(_name.text, l10n);
    final emailErrorText = emailError(_email.text, l10n);
    final phone = tunisiaPhone(_phone.value);
    final phoneErrorText = phone == null ? l10n.invalidPhone : null;
    final passwordErrorText = passwordError(_password.text, l10n);
    final salons = ref.read(salonsProvider).asData?.value;
    final locationIds = salons != null && salons.length == 1
        ? [salons.first.id]
        : _selected.toList();
    final salonErrorText = locationIds.isEmpty ? l10n.pickSalon : null;
    setState(() {
      _nameError = nameErrorText;
      _emailError = emailErrorText;
      _phoneError = phoneErrorText;
      _passwordError = passwordErrorText;
      _salonError = salonErrorText;
      _formError = null;
    });
    if (nameErrorText != null ||
        emailErrorText != null ||
        phoneErrorText != null ||
        passwordErrorText != null ||
        salonErrorText != null) {
      return;
    }

    setState(() => _loading = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .register(
            fullName: _name.text.trim(),
            email: _email.text.trim().toLowerCase(),
            phone: phone!,
            password: _password.text,
            address: '',
            mapLink: '',
            locationIds: locationIds,
          );
      if (!mounted) return;
      context.go('/pending');
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _formError = apiErrorText(l10n, error));
    } catch (error) {
      if (!mounted) return;
      setState(() => _formError = apiErrorText(l10n, error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final salons = ref.watch(salonsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.createAccount),
        leading: const BackToHubButton(),
        leadingWidth: 140,
      ),
      body: ResponsiveCenter(
        child: ListView(
          children: [
            SbTextField(
              controller: _name,
              label: l10n.fullNameLabel,
              errorText: _nameError,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpace.sm),
            SbTextField(
              controller: _email,
              label: l10n.emailLabel,
              errorText: _emailError,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpace.sm),
            SbPhoneField(
              controller: _phone,
              label: l10n.phoneLabel,
              hint: l10n.phoneHint,
              errorText: _phoneError,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpace.sm),
            SbTextField(
              controller: _password,
              label: l10n.passwordLabel,
              hint: l10n.passwordTooShort,
              errorText: _passwordError,
              obscure: _obscure,
              obscureLabel: _obscure ? l10n.showPassword : l10n.hidePassword,
              onToggleObscure: () => setState(() => _obscure = !_obscure),
            ),
            if ((salons.asData?.value.length ?? 0) != 1) ...[
              const SizedBox(height: AppSpace.md),
              Text(
                l10n.salonsLabel,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpace.xs),
              salons.when(
                loading: () => const Column(
                  children: [
                    SettingsTileSkeleton(),
                    SizedBox(height: AppSpace.xs),
                    SettingsTileSkeleton(),
                  ],
                ),
                error: (error, _) => ErrorView(
                  message: apiErrorText(l10n, error),
                  onRetry: () => ref.invalidate(salonsProvider),
                ),
                data: (items) {
                  if (items.isEmpty) {
                    return EmptyState(
                      title: l10n.noSalons,
                      body: l10n.noSalonsBody,
                    );
                  }
                  return Wrap(
                    spacing: AppSpace.xs,
                    runSpacing: AppSpace.xs,
                    children: [for (final salon in items) _salonChip(salon)],
                  );
                },
              ),
              if (_salonError != null) ...[
                const SizedBox(height: AppSpace.xs),
                Text(
                  _salonError!,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: colors.clay),
                ),
              ],
            ],
            if (_formError != null) ...[
              const SizedBox(height: AppSpace.sm),
              Text(
                _formError!,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: colors.clay),
              ),
            ],
            const SizedBox(height: AppSpace.md),
            SbButton(
              label: l10n.sendRequest,
              loading: _loading,
              onPressed: _loading ? null : _submit,
            ),
            const SizedBox(height: AppSpace.sm),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.alreadyAccount,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                TextButton(
                  onPressed: () => context.go('/login'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(
                      AppLayout.minTarget,
                      AppLayout.minTarget,
                    ),
                  ),
                  child: Text(l10n.signIn),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _salonChip(Salon salon) {
    final selected = _selected.contains(salon.id);
    return SbChip(
      label: '${salon.name} · ${salon.city}',
      selected: selected,
      onTap: () {
        setState(() {
          if (selected) {
            _selected.remove(salon.id);
          } else {
            _selected.add(salon.id);
          }
          _salonError = null;
        });
      },
    );
  }
}
