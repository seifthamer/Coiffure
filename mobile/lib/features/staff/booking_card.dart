import 'package:flutter/material.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/sb_card.dart';
import '../client_booking/booking_format.dart';
import 'staff_actions.dart';
import 'staff_booking.dart';

class BookingCard extends StatelessWidget {
  const BookingCard({
    required this.booking,
    this.onTap,
    this.onStatus,
    this.actions,
    this.asPending = false,
    super.key,
  });

  final StaffBooking booking;
  final VoidCallback? onTap;
  final Future<void> Function(String status)? onStatus;
  final List<Widget>? actions;

  /// Employee orders show a booked visit as pending until it is completed.
  final bool asPending;

  @override
  Widget build(BuildContext context) {
    final card = _Body(
      booking: booking,
      onTap: onTap,
      actions: actions,
      asPending: asPending,
    );
    if (onStatus == null) return card;
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    if (booking.status == 'completed') {
      return Dismissible(
        key: ValueKey('${booking.id}-done'),
        direction: DismissDirection.startToEnd,
        confirmDismiss: (_) async {
          final ok = await confirmAction(context, title: l10n.confirmStatus);
          if (!ok) return false;
          await onStatus!('confirmed');
          return false;
        },
        background: _Swipe(
          label: l10n.markPending,
          color: colors.brass,
          start: true,
        ),
        child: card,
      );
    }
    if (booking.status != 'confirmed') return card;
    return Dismissible(
      key: ValueKey(booking.id),
      confirmDismiss: (direction) async {
        final status = direction == DismissDirection.startToEnd
            ? 'completed'
            : 'cancelled';
        final ok = await confirmAction(context, title: l10n.confirmStatus);
        if (!ok) return false;
        await onStatus!(status);
        return false;
      },
      background: _Swipe(label: l10n.markDone, color: colors.moss, start: true),
      secondaryBackground: _Swipe(
        label: l10n.cancelBooking,
        color: colors.clay,
        start: false,
      ),
      child: card,
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status, required this.asPending});

  final String status;
  final bool asPending;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = statusColor(context.colors, status);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpace.sm,
          vertical: AppSpace.xs / 2,
        ),
        child: Text(
          asPending && status == 'confirmed'
              ? l10n.statusPending
              : statusLabel(l10n, status),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
        ),
      ),
    );
  }
}

class _Swipe extends StatelessWidget {
  const _Swipe({required this.label, required this.color, required this.start});

  final String label;
  final Color color;
  final bool start;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: start
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.sm),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Text(label, style: Theme.of(context).textTheme.labelLarge),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.booking,
    this.onTap,
    this.actions,
    this.asPending = false,
  });

  final StaffBooking booking;
  final VoidCallback? onTap;
  final List<Widget>? actions;
  final bool asPending;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return SbCard(
      onTap: onTap,
      onLongPress: onTap,
      semanticLabel: booking.clientLabel,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: AppSpace.xs,
              color: statusColor(context.colors, booking.status),
            ),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Hero(
                    tag: 'booking-${booking.id}',
                    child: Text(
                      '${booking.startTime}–${booking.endTime}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  if (booking.date.isNotEmpty)
                    Text(
                      formatIsoDate(booking.date, language),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  Text(
                    booking.clientLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  if (booking.employeeName.trim().isNotEmpty)
                    Text(
                      booking.employeeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  if (booking.isOpen)
                    Text(
                      l10n.bookingOpen,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: context.colors.brass,
                      ),
                    ),
                  if (booking.address.isNotEmpty)
                    Text(
                      booking.address,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  Text(
                    '${booking.locationName} · ${serviceNames(booking.services, language)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpace.xs),
                  Row(
                    children: [
                      Flexible(
                        child: _StatusBadge(
                          status: booking.status,
                          asPending: asPending,
                        ),
                      ),
                      const SizedBox(width: AppSpace.xs),
                      Flexible(
                        child: Text(
                          money(l10n, booking.totalPrice),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                  if (actions != null) ...[
                    const SizedBox(height: AppSpace.xs),
                    Wrap(spacing: AppSpace.xs, children: actions!),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
