import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/sb_button.dart';
import '../../core/widgets/sb_card.dart';
import '../../core/widgets/sb_toast.dart';
import '../client_booking/booking_format.dart';
import '../employee/employee_repository.dart';
import '../employee/employee_shell.dart';
import '../staff/staff_actions.dart';
import '../staff/staff_booking.dart';
import 'admin_repository.dart';
import 'bookings_screen.dart';

class OrderDetailScreen extends ConsumerStatefulWidget {
  const OrderDetailScreen({required this.booking, super.key});

  final StaffBooking booking;

  @override
  ConsumerState<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends ConsumerState<OrderDetailScreen> {
  late StaffBooking _booking = widget.booking;
  var _saving = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final colors = context.colors;
    final barber = _booking.employeeName.trim().isEmpty
        ? l10n.bookingOpen
        : _booking.employeeName;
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
                    _booking.code,
                    style: Theme.of(
                      context,
                    ).textTheme.headlineMedium?.copyWith(color: colors.brass),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  _Fact(
                    label: l10n.dateLabel,
                    value:
                        '${formatIsoDate(_booking.date, language)} · ${_booking.startTime}–${_booking.endTime}',
                  ),
                  _Fact(label: l10n.clientLabel, value: _booking.clientLabel),
                  _Fact(label: l10n.barberLabel, value: barber),
                  _Fact(label: l10n.stepSalon, value: _booking.locationName),
                  _Fact(
                    label: l10n.stepServices,
                    value: serviceNames(_booking.services, language),
                  ),
                  _Fact(
                    label: l10n.durationLabel,
                    value: l10n.durationMinutes(_booking.totalDurationMin),
                  ),
                  _Fact(
                    label: l10n.toPayLabel,
                    value: money(l10n, _booking.totalPrice),
                  ),
                  _Fact(
                    label: l10n.orderStatus,
                    value: statusLabel(l10n, _booking.status),
                    valueColor: statusColor(colors, _booking.status),
                  ),
                  if (_booking.clientPhone.isNotEmpty)
                    _Fact(label: l10n.phoneLabel, value: _booking.clientPhone),
                  if (_booking.note.isNotEmpty)
                    _Fact(label: l10n.noteLabel, value: _booking.note),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            if (_booking.status == 'confirmed') ...[
              SbButton(
                label: l10n.markDone,
                loading: _saving,
                onPressed: _saving ? null : () => _set('completed'),
              ),
              const SizedBox(height: AppSpace.xs),
              SbButton(
                label: l10n.markNoShow,
                variant: SbButtonVariant.secondary,
                onPressed: _saving
                    ? null
                    : () => _set('no_show', confirm: true),
              ),
              const SizedBox(height: AppSpace.xs),
              SbButton(
                label: l10n.cancelBooking,
                variant: SbButtonVariant.ghost,
                onPressed: _saving
                    ? null
                    : () => _set('cancelled', confirm: true),
              ),
            ] else if (_booking.status == 'completed')
              SbButton(
                label: l10n.markPending,
                loading: _saving,
                onPressed: _saving ? null : () => _set('confirmed'),
              ),
            const SizedBox(height: AppSpace.sm),
            SbButton(
              label: l10n.editBooking,
              variant: SbButtonVariant.secondary,
              onPressed: _saving ? null : _edit,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _edit() async {
    final next = await showModalBottomSheet<StaffBooking>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => AdminBookingEditSheet(
        booking: _booking,
        query: BookingsQuery(from: _booking.date, to: _booking.date),
      ),
    );
    if (next == null || !mounted) return;
    setState(() => _booking = next);
  }

  Future<void> _set(String status, {bool confirm = false}) async {
    final l10n = AppLocalizations.of(context);
    if (confirm) {
      final ok = await confirmAction(context, title: l10n.confirmStatus);
      if (!ok || !mounted) return;
    }
    setState(() => _saving = true);
    try {
      final next = await ref
          .read(adminRepositoryProvider)
          .updateBooking(_booking.id, status: status);
      buzz();
      ref.invalidate(adminBookingsProvider);
      ref.invalidate(dashboardProvider);
      if (!mounted) return;
      setState(() => _booking = next);
    } on ApiException catch (error) {
      if (!mounted) return;
      showSbToast(context, apiErrorText(l10n, error), kind: SbToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: valueColor),
          ),
        ],
      ),
    );
  }
}
