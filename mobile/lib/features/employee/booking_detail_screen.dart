import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/sb_button.dart';
import '../../core/widgets/sb_card.dart';
import '../chat/chat_screen.dart';
import '../client_booking/booking_format.dart';
import '../staff/staff_actions.dart';
import '../staff/staff_booking.dart';
import 'booking_status_actions.dart';
import 'employee_shell.dart';

class BookingDetailScreen extends ConsumerStatefulWidget {
  const BookingDetailScreen({required this.booking, super.key});

  final StaffBooking booking;

  @override
  ConsumerState<BookingDetailScreen> createState() =>
      _BookingDetailScreenState();
}

class _BookingDetailScreenState extends ConsumerState<BookingDetailScreen> {
  late StaffBooking booking = widget.booking;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final colors = context.colors;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.bookingDetail)),
      body: StaffPage(
        child: ListView(
          padding: const EdgeInsetsDirectional.all(AppSpace.sm),
          children: [
            SbCard(
              razorCut: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    booking.code,
                    style: Theme.of(
                      context,
                    ).textTheme.headlineMedium?.copyWith(color: colors.brass),
                  ),
                  Text(
                    l10n.clientLabel,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    booking.clientLabel,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (booking.isOpen)
                    Text(
                      l10n.bookingOpen,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: colors.brass),
                    ),
                  if (booking.address.isNotEmpty)
                    Text(
                      booking.address,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  if (booking.facebook.isNotEmpty)
                    Text(
                      booking.facebook,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  if (booking.instagram.isNotEmpty)
                    Text(
                      booking.instagram,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  Text(
                    '${formatIsoDate(booking.date, language)} · ${booking.startTime}–${booking.endTime}',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  Text(
                    booking.status == 'confirmed'
                        ? l10n.statusPending
                        : statusLabel(l10n, booking.status),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: statusColor(colors, booking.status),
                    ),
                  ),
                  const SizedBox(height: AppSpace.xs),
                  for (final service in booking.services)
                    Text(
                      '${service.name.forLanguage(language)} · ${money(l10n, service.price)}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  Text(
                    money(l10n, booking.totalPrice),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (booking.note.isNotEmpty)
                    Text(
                      booking.note,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            BookingStatusActions(
              booking: booking,
              onUpdated: (next) => setState(() => booking = next),
            ),
            if (booking.source == 'app') ...[
              const SizedBox(height: AppSpace.sm),
              SbButton(
                label: l10n.chatOpenWithClient,
                variant: SbButtonVariant.secondary,
                onPressed: () =>
                    openBookingChat(context, booking.id, booking.clientLabel),
              ),
            ],
            if (booking.mapLink.isNotEmpty) ...[
              const SizedBox(height: AppSpace.sm),
              SbButton(
                label: l10n.openMap,
                onPressed: () => openLink(booking.mapLink),
              ),
            ],
            if (booking.clientPhone.isNotEmpty) ...[
              const SizedBox(height: AppSpace.sm),
              SbButton(
                label: l10n.callSalon,
                onPressed: () => callPhone(booking.clientPhone),
              ),
              const SizedBox(height: AppSpace.xs),
              SbButton(
                label: l10n.whatsapp,
                variant: SbButtonVariant.secondary,
                onPressed: () => openWhatsapp(booking.clientPhone),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
