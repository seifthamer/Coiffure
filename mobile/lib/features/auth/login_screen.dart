import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/sb_direction_icon.dart';
import '../../core/widgets/sb_toast.dart';
import '../settings/preferences.dart';
import 'auth_controller.dart';
import 'social_sign_in.dart';
import 'login/login_cosmic_background.dart';
import 'login/login_glass_card.dart';
import 'login/login_neon_field.dart';
import 'login/login_sign_in_button.dart';
import 'login/login_style.dart';
import 'login/login_success_mark.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _email = TextEditingController();
  final _password = TextEditingController();
  late final AnimationController _entrance;
  String? _emailError;
  String? _passwordError;
  String? _formError;
  var _obscure = true;
  var _loading = false;
  var _failed = false;
  var _succeeded = false;
  var _opened = false;
  var _authRun = 0;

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
    _email.dispose();
    _password.dispose();
    _entrance.dispose();
    super.dispose();
  }

  Future<void> _openClientHome() async {
    await ref.read(lastRoleProvider.notifier).remember('client');
    if (!mounted) return;
    context.go('/client');
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final emailErrorText = emailError(_email.text, l10n);
    final passwordErrorText = passwordError(_password.text, l10n);
    if (emailErrorText != null || passwordErrorText != null) {
      setState(() {
        _emailError = emailErrorText;
        _passwordError = passwordErrorText;
        _formError = null;
        _failed = false;
        _succeeded = false;
      });
      return;
    }

    final run = ++_authRun;
    setState(() {
      _emailError = null;
      _passwordError = null;
      _formError = null;
      _loading = true;
      _failed = false;
      _succeeded = false;
    });

    try {
      await ref
          .read(authControllerProvider.notifier)
          .login(
            email: _email.text.trim().toLowerCase(),
            password: _password.text,
            onAuthenticated: () => _revealSuccess(run),
          );
      if (!mounted || run != _authRun) return;
      TextInput.finishAutofillContext(shouldSave: true);
      final signedIn = ref.read(authControllerProvider).user?.role;
      if (signedIn == 'client') {
        await ref.read(lastRoleProvider.notifier).remember('client');
        if (!mounted || run != _authRun) return;
        context.go('/client');
        return;
      }
      final role = signedIn == 'admin' ? 'admin' : 'employee';
      final door = ref.read(staffDoorProvider);
      await ref.read(lastRoleProvider.notifier).remember(role);
      if (!mounted || run != _authRun) return;
      if (door != null && door != role) {
        showSbToast(
          context,
          AppLocalizations.of(context).roleMismatch,
          kind: SbToastKind.warning,
        );
      }
      context.go(role == 'admin' ? '/admin' : '/employee');
    } on ApiException catch (error) {
      if (!mounted || run != _authRun) return;
      if (error.code == 'ACCOUNT_PENDING') {
        context.go('/pending');
        return;
      }
      _showFailure(apiErrorText(l10n, error));
    } catch (error) {
      if (!mounted || run != _authRun) return;
      _showFailure(apiErrorText(l10n, error));
    } finally {
      if (mounted && run == _authRun && !_succeeded) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _revealSuccess(int run) async {
    if (!mounted || run != _authRun) return;
    setState(() => _succeeded = true);
    final reduce = MediaQuery.disableAnimationsOf(context);
    await Future<void>.delayed(reduce ? AppMotion.fast : AppMotion.splash);
  }

  void _showFailure(String message) {
    TextInput.finishAutofillContext(shouldSave: false);
    setState(() {
      _failed = true;
      _succeeded = false;
      _formError = message;
    });
  }

  double _fillHeight(BuildContext context, double maxHeight) {
    final available =
        maxHeight -
        AppSpace.xs -
        AppSpace.lg -
        MediaQuery.viewInsetsOf(context).bottom;
    return available < 0 ? 0 : available;
  }

  Future<void> _forgot() async {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    await showDialog<void>(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: colors.bone.withValues(alpha: 0),
          elevation: 0,
          insetPadding: const EdgeInsets.all(AppSpace.md),
          child: LoginGlassCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.forgotPassword,
                  textAlign: TextAlign.center,
                  style: loginText(
                    context,
                    size: AppType.title,
                    weight: FontWeight.w700,
                    color: colors.text,
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                Text(
                  l10n.forgotPasswordBody,
                  textAlign: TextAlign.center,
                  style: loginText(
                    context,
                    size: AppType.bodySm,
                    color: colors.text.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: AppSpace.md),
                LoginSignInButton(
                  label: l10n.backToLogin,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final door = ref.watch(staffDoorProvider);
    final title = switch (door) {
      'admin' => l10n.loginAdmin,
      'employee' => l10n.loginEmployee,
      _ => null,
    };
    final reduce = MediaQuery.disableAnimationsOf(context);
    final medium = windowSizeOf(context) == WindowSize.medium;
    final horizontal = medium ? AppSpace.lg : AppSpace.sm;
    final busy = _loading || _succeeded;
    final colors = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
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
                                  onPressed: () => context.go('/'),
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
                                child: _card(context, l10n, title, busy),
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
                                          key: ValueKey(
                                            '$_authRun-$_succeeded',
                                          ),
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
    String? title,
    bool busy,
  ) {
    final door = ref.watch(staffDoorProvider);
    final colors = context.colors;
    final muted = colors.text.withValues(alpha: 0.62);
    return LoginGlassCard(
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              label: '${l10n.loginHeadlineTop} ${l10n.loginHeadlineBottom}',
              child: ExcludeSemantics(
                child: Column(
                  children: [
                    Text(
                      l10n.loginHeadlineTop,
                      textAlign: TextAlign.center,
                      style: loginText(
                        context,
                        size: AppType.display,
                        weight: FontWeight.w700,
                        color: colors.text,
                        height: 0.95,
                        tracking: 1.4,
                      ),
                    ),
                    Text(
                      l10n.loginHeadlineBottom,
                      textAlign: TextAlign.center,
                      style: loginText(
                        context,
                        size: AppType.display,
                        weight: FontWeight.w700,
                        color: colors.text,
                        height: 0.95,
                        tracking: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (title != null) ...[
              const SizedBox(height: AppSpace.xs),
              Text(
                title,
                textAlign: TextAlign.center,
                style: loginText(
                  context,
                  size: AppType.caption,
                  color: colors.brass,
                  tracking: 1.2,
                ),
              ),
            ],
            const SizedBox(height: AppSpace.lg),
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
            LoginNeonField(
              controller: _password,
              label: l10n.passwordLabel,
              icon: Icons.lock_outline_rounded,
              errorText: _passwordError,
              hint: _passwordError == null ? l10n.passwordTooShort : null,
              enabled: !busy,
              obscure: _obscure,
              obscureLabel: _obscure ? l10n.showPassword : l10n.hidePassword,
              onToggleObscure: () => setState(() => _obscure = !_obscure),
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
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
              label: l10n.signIn,
              loading: _loading && !_succeeded,
              onPressed: busy ? null : _submit,
            ),
            if (door != 'admin' && door != 'employee')
              SocialSignIn(footer: true, onSuccess: _openClientHome),
            const SizedBox(height: AppSpace.xs),
            Center(
              child: TextButton(
                onPressed: busy ? null : _forgot,
                style: ButtonStyle(
                  foregroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.disabled)) {
                      return muted.withValues(alpha: 0.4);
                    }
                    if (states.contains(WidgetState.hovered) ||
                        states.contains(WidgetState.pressed)) {
                      return colors.brass;
                    }
                    return muted;
                  }),
                  overlayColor: WidgetStateProperty.all(
                    colors.brass.withValues(alpha: 0.08),
                  ),
                  minimumSize: const WidgetStatePropertyAll(
                    Size(AppLayout.minTarget, AppLayout.minTarget),
                  ),
                ),
                child: Text(
                  l10n.forgotPassword,
                  style: loginText(context, size: AppType.bodySm),
                ),
              ),
            ),
            if (door != 'admin')
              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l10n.noAccountYet,
                      style: loginText(
                        context,
                        size: AppType.bodySm,
                        color: muted,
                      ),
                    ),
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => context.push(
                              door == 'client' ? '/client/join' : '/register',
                            ),
                      style: TextButton.styleFrom(
                        foregroundColor: colors.brass,
                        minimumSize: const Size(
                          AppLayout.minTarget,
                          AppLayout.minTarget,
                        ),
                      ),
                      child: Text(
                        l10n.createAccount,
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
          ],
        ),
      ),
    );
  }
}
