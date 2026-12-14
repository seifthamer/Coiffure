import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/sb_card.dart';
import '../../auth/auth_controller.dart';
import '../booking_flow.dart';
import '../booking_format.dart';
import '../models.dart';
import 'barber_step.dart';

class ConfirmStep extends ConsumerWidget {
  const ConfirmStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final draft = ref.watch(bookingFlowProvider);
    final name = ref.watch(authControllerProvider).user?.fullName ?? '';
    final colors = context.colors;
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpace.sm,
        AppSpace.xs,
        AppSpace.sm,
        AppSpace.sm,
      ),
      children: [
        if (draft.barber != null) ...[
          ChosenBarberBanner(barber: draft.barber!),
          const SizedBox(height: AppSpace.sm),
        ],
        SbCard(
          razorCut: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.summaryLabel,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                '${formatIsoDate(draft.date ?? '', language)} · ${draft.startTime ?? ''}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              Text(
                draft.salon?.name ?? '',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              if (name.trim().isNotEmpty)
                Text(
                  l10n.bookedAs(name.trim()),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              const SizedBox(height: AppSpace.xs),
              for (final service in draft.services)
                Text(
                  '${service.name.forLanguage(language)} · ${l10n.priceAmount(formatAmount(service.price))}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              const SizedBox(height: AppSpace.xs),
              Text(
                '${l10n.priceAmount(formatAmount(draft.totalPrice))} · ${l10n.durationMinutes(draft.totalDuration)}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                l10n.payAtSalon,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: colors.brass),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
