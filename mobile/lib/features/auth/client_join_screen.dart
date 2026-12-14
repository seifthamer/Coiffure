import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phone_input/phone_input_package.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/sb_direction_icon.dart';
import '../../core/widgets/sb_phone_field.dart';
import '../client_booking/widgets/address_map_field.dart';
import '../settings/preferences.dart';
import 'auth_controller.dart';
import 'login/login_cosmic_background.dart';
import 'login/login_glass_card.dart';
import 'login/login_neon_field.dart';
import 'login/login_sign_in_button.dart';
import 'login/login_style.dart';
import 'login/login_success_mark.dart';
import 'social_sign_in.dart';

class ClientJoinScreen extends ConsumerStatefulWidget {
  const ClientJoinScreen({this.forEmployee = false, super.key});

  final bool forEmployee;

  @override
  ConsumerState<ClientJoinScreen> createState() => _ClientJoinScreenState();
}

class _ClientJoinScreenState extends ConsumerState<ClientJoinScreen>
    with SingleTickerProviderStateMixin {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = PhoneController(null);
  final _address = TextEditingController();
  final _map = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String? _nameError;
  String? _emailError;
  String? _phoneError;
  String? _addressError;
  String? _mapError;
  String? _passwordError;
  String? _confirmError;
  String? _formError;
  var _hidePassword = true;
  var _hideConfirm = true;
  var _loading = false;
  var _succeeded = false;
  var _failed = false;
  var _opened = false;
  var _run = 0;
  late final AnimationController _entrance;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(vsync: this, duration: AppMotion.splash);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_opened) return;
    _opened = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _entrance.value = 1;
    } else {
      _entrance.forward();
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _address.dispose();
    _map.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _finish() {
    if (!mounted) return;
    if (context.canPop()) context.pop(true);
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final nameErrorText = nameError(_name.text, l10n);
    final emailErrorText = emailError(_email.text, l10n);
    final phone = tunisiaPhone(_phone.value);
    final phoneErrorText = phone == null ? l10n.invalidPhone : null;
    final needsPlace = widget.forEmployee;
    final addressOk = !needsPlace || _address.text.trim().length >= 4;
    final mapOk = !needsPlace || validMapLink(_map.text);
    final passwordErrorText = passwordError(_password.text, l10n);
    final confirmErrorText = confirmPasswordError(
      _password.text,
      _confirm.text,
      l10n,
    );
    setState(() {
      _nameError = nameErrorText;
      _emailError = emailErrorText;
      _phoneError = phoneErrorText;
      _addressError = !needsPlace || addressOk ? null : l10n.fieldRequired;
      _mapError = !needsPlace || mapOk ? null : l10n.mapLinkInvalid;
      _passwordError = passwordErrorText;
      _confirmError = confirmErrorText;
      _formError = null;
      _failed = false;
      _succeeded = false;
    });
    if (nameErrorText != null ||
        emailErrorText != null ||
        phoneErrorText != null ||
        !addressOk ||
        !mapOk ||
        passwordErrorText != null ||
        confirmErrorText != null) {
      return;
    }
    final run = ++_run;
    setState(() {
      _loading = true;
      _failed = false;
      _succeeded = false;
      _formError = null;
    });
    try {
      final fullName = _name.text.trim();
      final email = _email.text.trim().toLowerCase();
      if (widget.forEmployee) {
        await ref
            .read(authControllerProvider.notifier)
            .register(
              fullName: fullName,
              email: email,
              phone: phone!,
              password: _password.text,
              address: _address.text.trim(),
              mapLink: _map.text.trim(),
            );
        await _showMark(run);
        if (!mounted || run != _run) return;
        context.go('/pending');
        return;
      }
      await ref
          .read(authControllerProvider.notifier)
          .registerClient(
            fullName: fullName,
            email: email,
            phone: phone!,
            password: _password.text,
            onRegistered: () => _showMark(run),
          );
      if (!mounted || run != _run) return;
      _finish();
    } on ApiException catch (error) {
      if (!mounted || run != _run) return;
      _showFailure(apiErrorText(l10n, error));
    } catch (error) {
      if (!mounted || run != _run) return;
      _showFailure(apiErrorText(l10n, error));
    } finally {
      if (mounted && run == _run && !_succeeded) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _showMark(int run) async {
    if (!mounted || run != _run) return;
    setState(() => _succeeded = true);
    final reduce = MediaQuery.disableAnimationsOf(context);
    await Future<void>.delayed(reduce ? AppMotion.fast : AppMotion.splash);
  }

  void _showFailure(String message) {
    setState(() {
      _failed = true;
      _succeeded = false;
      _formError = message;
    });
  }

  void _leave() {
    if (context.canPop()) {
      context.pop(false);
      return;
    }
    context.go(widget.forEmployee ? '/' : '/client');
  }

  double _fillHeight(BuildContext context, double maxHeight) {
    final available =
        maxHeight -
        AppSpace.xs -
        AppSpace.lg -
        MediaQuery.viewInsetsOf(context).bottom;
    return available < 0 ? 0 : available;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final medium = windowSizeOf(context) == WindowSize.medium;
    final horizontal = medium ? AppSpace.lg : AppSpace.sm;
    final busy = _loading || _succeeded;
    final title = widget.forEmployee ? l10n.createAccount : l10n.joinTitle;
    final hint = widget.forEmployee ? l10n.pendingBody : l10n.joinHint;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: colors.bone.withValues(alpha: 0),
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: dark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: colors.bone,
        systemNavigationBarIconBrightness: dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: colors.bone,
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            const Positioned.fill(
              child: ExcludeSemantics(child: LoginCosmicBackground()),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.fromLTRB(
                      horizontal,
                      AppSpace.xs,
                      horizontal,
                      AppSpace.lg + MediaQuery.viewInsetsOf(context).bottom,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: _fillHeight(context, constraints.maxHeight),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppLayout.contentMax,
                          ),
                          child: Column(
                            children: [
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: TextButton.icon(
                                  onPressed: busy ? null : _leave,
                                  style: TextButton.styleFrom(
                                    foregroundColor: colors.text,
                                    minimumSize: const Size(
                                      AppLayout.minTarget,
                                      AppLayout.minTarget,
                                    ),
                                  ),
                                  icon: SbDirectionIcon(
                                    back: true,
                                    color: colors.text,
                                  ),
                                  label: Text(
                                    l10n.backToHub,
                                    style: loginText(
                                      context,
                                      size: AppType.bodySm,
                                      color: colors.text,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpace.sm),
                              AnimatedBuilder(
                                animation: _entrance,
                                builder: (context, child) {
                                  final t = Curves.easeOutCubic.transform(
                                    _entrance.value,
                                  );
                                  return IgnorePointer(
                                    ignoring: t < 1,
                                    child: Opacity(
                                      opacity: t,
                                      child: Transform.translate(
                                        offset: Offset(
                                          0,
                                          (1 - t) * AppMotion.slide,
                                        ),
                                        child: Transform.scale(
                                          scale: 0.94 + (0.06 * t),
                                          child: child,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                child: _card(
                                  context,
                                  l10n,
                                  colors,
                                  title,
                                  hint,
                                  busy,
                                ),
                              ),
                              AnimatedSize(
                                duration: reduce
                                    ? Duration.zero
                                    : AppMotion.normal,
                                curve: Curves.easeOutCubic,
                                alignment: Alignment.topCenter,
                                child: !_succeeded && !_failed
                                    ? const SizedBox(width: double.infinity)
                                    : Padding(
                                        padding: const EdgeInsets.only(
                                          top: AppSpace.sm,
                                        ),
                                        child: LoginResultMark(
                                          key: ValueKey('$_run-$_succeeded'),
                                          ok: _succeeded,
                                          label: _succeeded
                                              ? l10n.authGranted
                                              : (_formError ?? l10n.authDenied),
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(
    BuildContext context,
    AppLocalizations l10n,
    AppColors colors,
    String title,
    String hint,
    bool busy,
  ) {
    final muted = colors.text.withValues(alpha: 0.62);
    return LoginGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: loginText(
              context,
              size: AppType.headline,
              weight: FontWeight.w700,
              color: colors.text,
              height: 1.15,
            ),
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            hint,
            textAlign: TextAlign.center,
            style: loginText(context, size: AppType.bodySm, color: muted),
          ),
          const SizedBox(height: AppSpace.lg),
          LoginNeonField(
            controller: _name,
            label: l10n.fullNameLabel,
            icon: Icons.person_outline_rounded,
            errorText: _nameError,
            enabled: !busy,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
          ),
          const SizedBox(height: AppSpace.sm),
          LoginNeonField(
            controller: _email,
            label: l10n.emailLabel,
            icon: Icons.mail_outline_rounded,
            errorText: _emailError,
            enabled: !busy,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
          ),
          const SizedBox(height: AppSpace.sm),
          SbPhoneField(
            controller: _phone,
            label: l10n.phoneLabel,
            hint: l10n.phoneHint,
            errorText: _phoneError,
            textInputAction: TextInputAction.next,
            glass: true,
          ),
          if (widget.forEmployee) ...[
            const SizedBox(height: AppSpace.md),
            AddressMapField(
              address: _address,
              mapLink: _map,
              addressError: _addressError,
              mapError: _mapError,
              mapPreview: false,
            ),
          ],
          const SizedBox(height: AppSpace.md),
          LoginNeonField(
            controller: _password,
            label: l10n.passwordLabel,
            icon: Icons.lock_outline_rounded,
            hint: _passwordError == null ? l10n.passwordTooShort : null,
            errorText: _passwordError,
            enabled: !busy,
            obscure: _hidePassword,
            obscureLabel: _hidePassword ? l10n.showPassword : l10n.hidePassword,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            onToggleObscure: () =>
                setState(() => _hidePassword = !_hidePassword),
          ),
          const SizedBox(height: AppSpace.sm),
          LoginNeonField(
            controller: _confirm,
            label: l10n.confirmPasswordLabel,
            icon: Icons.lock_outline_rounded,
            errorText: _confirmError,
            enabled: !busy,
            obscure: _hideConfirm,
            obscureLabel: _hideConfirm ? l10n.showPassword : l10n.hidePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.newPassword],
            onToggleObscure: () => setState(() => _hideConfirm = !_hideConfirm),
            onSubmitted: busy ? null : (_) => _submit(),
          ),
          if (_formError != null) ...[
            const SizedBox(height: AppSpace.sm),
            Text(
              _formError!,
              style: loginText(
                context,
                size: AppType.bodySm,
                color: colors.clay,
              ),
            ),
          ],
          const SizedBox(height: AppSpace.md),
          LoginSignInButton(
            label: l10n.joinSubmit,
            loading: _loading && !_succeeded,
            onPressed: busy ? null : _submit,
          ),
          const SizedBox(height: AppSpace.xs),
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.alreadyAccount,
                  style: loginText(context, size: AppType.bodySm, color: muted),
                ),
                TextButton(
                  onPressed: busy
                      ? null
                      : () {
                          ref
                              .read(staffDoorProvider.notifier)
                              .select(
                                widget.forEmployee ? 'employee' : 'client',
                              );
                          context.push('/login');
                        },
                  style: TextButton.styleFrom(
                    foregroundColor: colors.brass,
                    minimumSize: const Size(
                      AppLayout.minTarget,
                      AppLayout.minTarget,
                    ),
                  ),
                  child: Text(
                    l10n.signIn,
                    style: loginText(
                      context,
                      size: AppType.bodySm,
                      weight: FontWeight.w600,
                      color: colors.brass,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (!widget.forEmployee) ...[
            const SizedBox(height: AppSpace.md),
            SocialSignIn(footer: true, onSuccess: _finish),
          ],
        ],
      ),
    );
  }
}
