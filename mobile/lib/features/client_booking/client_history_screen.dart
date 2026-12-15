import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/tunis_time.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/sb_button.dart';
import '../../core/widgets/sb_refresh.dart';
import '../../core/widgets/sb_toast.dart';
import '../chat/chat_screen.dart';
import '../staff/staff_actions.dart';
import 'booking_flow.dart';
import 'booking_format.dart';
import 'booking_repository.dart';
import 'cancel_booking.dart';
import 'last_booking.dart';
import 'widgets/booking_receipt.dart';

class ClientHistoryScreen extends ConsumerStatefulWidget {
  const ClientHistoryScreen({super.key});

  @override
  ConsumerState<ClientHistoryScreen> createState() =>
      _ClientHistoryScreenState();
}

class _ClientHistoryScreenState extends ConsumerState<ClientHistoryScreen> {
  var _cancelling = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final booking = ref.watch(lastBookingProvider);
    final start = booking == null ? null : DateTime.tryParse(booking.startAt);
    final canCancel =
        booking != null &&
        booking.status == 'confirmed' &&
        start != null &&
        canCancelAt(start, DateTime.now());
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navHistory)),
      body: ResponsiveCenter(
        child: SbRefresh(
          onRefresh: _reload,
          child: ListView(
            physics: sbRefreshPhysics,
            padding: const EdgeInsetsDirectional.all(AppSpace.sm),
            children: [
              if (booking == null) ...[
                EmptyState(
                  title: l10n.historyEmptyTitle,
                  body: l10n.historyEmptyBody,
                  icon: Icons.event_available_rounded,
                ),
                const SizedBox(height: AppSpace.md),
                SbButton(
                  label: l10n.bookNow,
                  onPressed: () => openBooking(context, ref),
                ),
              ] else ...[
                Text(
                  booking.isUpcoming ? l10n.upcomingTitle : l10n.myBooking,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  statusLabel(l10n, booking.status),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: statusColor(context.colors, booking.status),
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                BookingReceipt(booking: booking),
                const SizedBox(height: AppSpace.sm),
                Text(
                  l10n.payAtSalon,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: context.colors.brass),
                ),
                if (booking.id.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.md),
                  SbButton(
                    label: l10n.chatOpenWithBarber,
                    variant: SbButtonVariant.secondary,
                    onPressed: () => openBookingChat(
                      context,
                      booking.id,
                      booking.employeeName,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpace.md),
                SbButton(
                  label: l10n.newBooking,
                  onPressed: () => openBooking(context, ref),
                ),
                if (canCancel) ...[
                  const SizedBox(height: AppSpace.xs),
                  SbButton(
                    label: l10n.cancelBooking,
                    variant: SbButtonVariant.secondary,
                    loading: _cancelling,
                    onPressed: _cancelling
                        ? null
                        : () async {
                            setState(() => _cancelling = true);
                            await confirmCancelBooking(context, ref, booking);
                            if (mounted) setState(() => _cancelling = false);
                          },
                  ),
                ] else if (booking.status == 'confirmed') ...[
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    l10n.cancelTooLate,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ],
              const SizedBox(height: AppSpace.sm),
              SbButton(
                label: l10n.findWithCode,
                variant: SbButtonVariant.ghost,
                onPressed: () => context.push('/client/lookup'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _reload() async {
    final current = ref.read(lastBookingProvider);
    if (current == null ||
        current.code.isEmpty ||
        current.clientPhone.isEmpty) {
      return;
    }
    try {
      final updated = await ref
          .read(bookingRepositoryProvider)
          .lookup(code: current.code, phone: current.clientPhone);
      await ref.read(lastBookingProvider.notifier).remember(updated);
    } on ApiException catch (error) {
      if (!mounted) return;
      showSbToast(
        context,
        apiErrorText(AppLocalizations.of(context), error),
        kind: SbToastKind.error,
      );
    }
  }
}
