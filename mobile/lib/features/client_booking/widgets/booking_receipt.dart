import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/sb_card.dart';
import '../booking_format.dart';
import '../models.dart';

class BookingReceipt extends StatelessWidget {
  const BookingReceipt({required this.booking, super.key});

  final ClientBooking booking;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final services = booking.services
        .map((service) => service.name.forLanguage(language))
        .where((name) => name.isNotEmpty)
        .join(', ');
    return SbCard(
      razorCut: true,
      child: Column(
        children: [
          _Line(label: l10n.codeLabel, value: booking.code),
          _Line(
            label: l10n.clientLabel,
            value: booking.clientName.trim().isNotEmpty
                ? booking.clientName
                : booking.clientPhone,
          ),
          _Line(
            label: l10n.dateLabel,
            value:
                '${formatIsoDate(booking.date, language)} · ${booking.startTime}–${booking.endTime}',
          ),
          _Line(
            label: l10n.barberLabel,
            value: booking.employeeName.isEmpty
                ? l10n.bookingOpen
                : booking.employeeName,
          ),
          _Line(label: l10n.stepSalon, value: booking.location.name),
          _Line(label: l10n.stepServices, value: services),
          _Line(
            label: l10n.durationLabel,
            value: l10n.durationMinutes(booking.totalDurationMin),
          ),
          _Line(
            label: l10n.toPayLabel,
            value: l10n.priceAmount(formatAmount(booking.totalPrice)),
            emphasize: true,
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpace.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: emphasize ? colors.brass : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
