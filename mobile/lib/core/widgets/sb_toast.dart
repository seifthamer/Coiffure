import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';

enum SbToastKind { success, error, warning, info }

OverlayEntry? _popupToast;

void showSbToast(
  BuildContext context,
  String message, {
  SbToastKind kind = SbToastKind.info,
}) {
  final bar = _snackBar(context, message, kind);
  final popup = ModalRoute.of(context) is PopupRoute<dynamic>;
  if (!popup) {
    _dismissPopupToast();
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(bar);
    return;
  }

  // A sheet or dialog covers the page scaffold, so host the snackbar
  // on the root overlay where it stays visible.
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) {
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(bar);
    return;
  }
  _dismissPopupToast();
  final hostKey = GlobalKey<ScaffoldMessengerState>();
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) {
      final media = MediaQuery.of(context);
      return Positioned(
        left: 0,
        right: 0,
        bottom: media.viewInsets.bottom,
        height: 240,
        child: MediaQuery(
          data: media.removeViewInsets(removeBottom: true),
          child: ScaffoldMessenger(
            key: hostKey,
            child: const Scaffold(
              backgroundColor: Colors.transparent,
              resizeToAvoidBottomInset: false,
              body: SizedBox.shrink(),
            ),
          ),
        ),
      );
    },
  );
  _popupToast = entry;
  overlay.insert(entry);
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_popupToast != entry) return;
    final host = hostKey.currentState;
    if (host == null) {
      _dismissPopupToast();
      return;
    }
    host.showSnackBar(bar).closed.whenComplete(() {
      if (_popupToast == entry) _dismissPopupToast();
    });
  });
}

void _dismissPopupToast() {
  final entry = _popupToast;
  _popupToast = null;
  if (entry != null && entry.mounted) entry.remove();
}

SnackBar _snackBar(BuildContext context, String message, SbToastKind kind) {
  final l10n = AppLocalizations.of(context);
  final arabic = Localizations.localeOf(context).languageCode == 'ar';
  final colors = context.colors;
  final card = switch (kind) {
    SbToastKind.success => colors.brass,
    SbToastKind.error => colors.gold,
    SbToastKind.warning => colors.gold,
    SbToastKind.info => colors.surface,
  };
  final onCard = kind == SbToastKind.info ? colors.text : colors.ink;
  final contentType = switch (kind) {
    SbToastKind.success => ContentType.success,
    SbToastKind.error => ContentType.failure,
    SbToastKind.warning => ContentType.warning,
    SbToastKind.info => ContentType.help,
  };
  final title = switch (kind) {
    SbToastKind.success => l10n.snackSuccessTitle,
    SbToastKind.error => l10n.snackFailureTitle,
    SbToastKind.warning => l10n.snackWarningTitle,
    SbToastKind.info => l10n.snackInfoTitle,
  };
  return SnackBar(
    elevation: 0,
    behavior: SnackBarBehavior.floating,
    backgroundColor: Colors.transparent,
    padding: EdgeInsets.zero,
    clipBehavior: Clip.none,
    content: AwesomeSnackbarContent(
      title: title,
      message: message,
      contentType: contentType,
      color: card,
      titleTextStyle: appFont(
        arabic: arabic,
        display: true,
        size: AppType.title,
        weight: FontWeight.w600,
        height: 1.15,
        color: onCard,
      ),
      messageTextStyle: appFont(
        arabic: arabic,
        display: false,
        size: AppType.bodySm,
        height: 1.3,
        color: onCard,
      ),
    ),
  );
}
