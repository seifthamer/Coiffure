import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/dio_client.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/sb_button.dart';
import '../../core/widgets/sb_toast.dart';
import 'auth_controller.dart';
import 'google_identity.dart';
import 'login/login_sign_in_button.dart';

class SocialSignIn extends ConsumerStatefulWidget {
  const SocialSignIn({this.onSuccess, this.footer = false, super.key});

  final VoidCallback? onSuccess;
  final bool footer;

  @override
  ConsumerState<SocialSignIn> createState() => _SocialSignInState();
}

class _SocialSignInState extends ConsumerState<SocialSignIn> {
  var _busy = false;

  bool get _google => kIsWeb || !Platform.isIOS;

  bool get _apple => !kIsWeb && Platform.isIOS;

  Future<void> _googleSignIn() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final token = await requestGoogleIdToken(ref.read(dioProvider));
      if (token == null || !mounted) return;
      await ref.read(authControllerProvider.notifier).signInWithGoogle(token);
      if (mounted) widget.onSuccess?.call();
    } on GoogleSignInException catch (error) {
      if (!mounted) return;
      showSbToast(
        context,
        error.unconfigured ? l10n.errorSocialUnavailable : l10n.errorGeneric,
        kind: SbToastKind.error,
      );
    } on ApiException catch (error) {
      if (mounted) {
        showSbToast(
          context,
          error.code == 'SOCIAL_UNAVAILABLE'
              ? l10n.errorSocialUnavailable
              : apiErrorText(l10n, error),
          kind: SbToastKind.error,
        );
      }
    } catch (_) {
      if (mounted) {
        showSbToast(context, l10n.errorGeneric, kind: SbToastKind.error);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _appleSignIn() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      final token = credential.identityToken;
      if (token == null || token.isEmpty) {
        if (mounted) {
          showSbToast(
            context,
            l10n.errorInvalidCredentials,
            kind: SbToastKind.error,
          );
        }
        return;
      }
      final name = [
        credential.givenName,
        credential.familyName,
      ].whereType<String>().where((part) => part.trim().isNotEmpty).join(' ');
      await ref
          .read(authControllerProvider.notifier)
          .signInWithApple(identityToken: token, fullName: name);
      if (mounted) widget.onSuccess?.call();
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code == AuthorizationErrorCode.canceled || !mounted) return;
      showSbToast(context, l10n.errorGeneric, kind: SbToastKind.error);
    } on ApiException catch (error) {
      if (mounted) {
        showSbToast(
          context,
          apiErrorText(l10n, error),
          kind: SbToastKind.error,
        );
      }
    } catch (_) {
      if (mounted) {
        showSbToast(context, l10n.errorGeneric, kind: SbToastKind.error);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = ref.watch(authControllerProvider).user != null;
    if (signedIn || (!_google && !_apple)) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final button = _google
        ? LoginSignInButton(
            label: l10n.continueGoogle,
            loading: _busy,
            onPressed: _busy ? null : _googleSignIn,
          )
        : SbButton(
            label: l10n.continueApple,
            variant: widget.footer
                ? SbButtonVariant.secondary
                : SbButtonVariant.primary,
            loading: _busy,
            onPressed: _busy ? null : _appleSignIn,
          );
    if (!widget.footer) {
      return Padding(
        padding: const EdgeInsetsDirectional.only(top: AppSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.socialHint,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpace.xs),
            button,
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Divider(color: colors.mist)),
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpace.sm,
              ),
              child: Text(
                l10n.joinOr,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            Expanded(child: Divider(color: colors.mist)),
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        button,
      ],
    );
  }
}
