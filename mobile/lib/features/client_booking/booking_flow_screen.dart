import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/models/salon.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import 'booking_flow.dart';
import '../auth/auth_repository.dart';
import '../settings/preferences.dart';
import 'steps/barber_step.dart';
import 'steps/confirm_step.dart';
import 'steps/datetime_step.dart';
import 'steps/services_step.dart';
import 'widgets/booking_progress.dart';
import 'widgets/summary_bar.dart';

class BookingFlowScreen extends ConsumerWidget {
  const BookingFlowScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(bookingFlowProvider);
    final colors = context.colors;
    void restoreSalon(List<Salon>? items) {
      if (items == null || items.isEmpty) return;
      if (ref.read(bookingFlowProvider).salon != null) return;
      final remembered = ref.read(rememberedSalonProvider);
      final match = items.where((salon) => salon.id == remembered);
      final salon = match.isEmpty
          ? (items.length == 1 ? items.first : null)
          : match.first;
      if (salon != null) {
        ref.read(bookingFlowProvider.notifier).selectSalon(salon);
      }
    }

    final loadedSalons = ref.watch(salonsProvider).asData?.value;
    ref.listen(salonsProvider, (_, next) => restoreSalon(next.asData?.value));
    if (draft.salon == null && loadedSalons != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        restoreSalon(loadedSalons);
      });
    }
    final title = switch (draft.step) {
      0 => draft.salon == null ? l10n.chooseSalon : l10n.stepServices,
      1 => l10n.chooseBarber,
      2 => l10n.stepWhen,
      _ => l10n.reviewBooking,
    };
    final action = switch (draft.step) {
      0 => l10n.chooseBarber,
      1 => l10n.chooseTime,
      2 => l10n.reviewBooking,
      _ => l10n.confirmReservation,
    };
    final notice = draft.notice;
    return PopScope(
      canPop: draft.step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) ref.read(bookingFlowProvider.notifier).back();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          leading: BackButton(
            onPressed: () {
              if (draft.step == 0) {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/client');
                }
              } else {
                ref.read(bookingFlowProvider.notifier).back();
              }
            },
          ),
        ),
        body: Column(
          children: [
            BookingProgress(step: draft.step),
            if (notice != null)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpace.sm,
                  0,
                  AppSpace.sm,
                  AppSpace.xs,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    apiErrorText(l10n, ApiException(notice)),
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: colors.clay),
                  ),
                ),
              ),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppLayout.contentMax,
                  ),
                  child: switch (draft.step) {
                    0 => const ServicesStep(),
                    1 => const BarberStep(),
                    2 => const DateTimeStep(),
                    _ => const ConfirmStep(),
                  },
                ),
              ),
            ),
            SummaryBar(
              serviceCount: draft.services.length,
              price: draft.totalPrice,
              durationMin: draft.totalDuration,
              loading: draft.submitting,
              label: action,
              onPressed: !draft.canContinue
                  ? null
                  : () async {
                      if (draft.step < 3) {
                        ref.read(bookingFlowProvider.notifier).next();
                        return;
                      }
                      final booking = await ref
                          .read(bookingFlowProvider.notifier)
                          .submit();
                      if (booking != null && context.mounted) {
                        ref.invalidate(bookingFlowProvider);
                        context.go('/client/booked');
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }
}
