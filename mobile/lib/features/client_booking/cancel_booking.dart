import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/api_exception.dart';
import '../../core/widgets/sb_prompt.dart';
import '../../core/widgets/sb_toast.dart';
import 'booking_repository.dart';
import 'last_booking.dart';
import 'models.dart';

Future<bool> askToCancelBooking(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => SbPrompt(
      icon: Icons.event_busy_rounded,
      title: l10n.cancelQuestion,
      confirmLabel: l10n.cancelBooking,
      cancelLabel: l10n.keepBooking,
      tone: SbPromptTone.clay,
    ),
  );
  return confirmed == true;
}

Future<bool> confirmCancelBooking(
  BuildContext context,
  WidgetRef ref,
  ClientBooking booking,
) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await askToCancelBooking(context);
  if (!confirmed || !context.mounted) return false;
  try {
    final updated = await ref
        .read(bookingRepositoryProvider)
        .cancel(code: booking.code, phone: booking.clientPhone);
    await ref.read(lastBookingProvider.notifier).remember(updated);
    return true;
  } on ApiException catch (error) {
    if (context.mounted) {
      showSbToast(context, apiErrorText(l10n, error), kind: SbToastKind.error);
    }
    return false;
  } catch (_) {
    if (context.mounted) {
      showSbToast(context, l10n.errorGeneric, kind: SbToastKind.error);
    }
    return false;
  }
}
