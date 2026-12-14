import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/sb_toast.dart';
import '../staff/staff_actions.dart';
import '../staff/staff_booking.dart';
import 'employee_repository.dart';

Future<StaffBooking?> changeBookingStatus(
  BuildContext context,
  WidgetRef ref, {
  required String id,
  required String status,
  bool confirm = false,
}) async {
  final l10n = AppLocalizations.of(context);
  if (confirm) {
    final ok = await confirmAction(context, title: l10n.confirmStatus);
    if (!ok || !context.mounted) return null;
  }
  try {
    final next = await ref
        .read(employeeRepositoryProvider)
        .setStatus(id, status);
    buzz();
    ref.invalidate(myBookingsProvider);
    return next;
  } on ApiException catch (error) {
    if (context.mounted) {
      showSbToast(context, apiErrorText(l10n, error), kind: SbToastKind.error);
    }
    return null;
  }
}

class BookingStatusActions extends ConsumerStatefulWidget {
  const BookingStatusActions({
    required this.booking,
    this.onUpdated,
    super.key,
  });

  final StaffBooking booking;
  final ValueChanged<StaffBooking>? onUpdated;

  @override
  ConsumerState<BookingStatusActions> createState() =>
      _BookingStatusActionsState();
}

class _BookingStatusActionsState extends ConsumerState<BookingStatusActions> {
  var _busy = false;

  StaffBooking get booking => widget.booking;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (booking.isOpen) {
      return _ActionButton(
        label: l10n.acceptBooking,
        icon: Icons.how_to_reg_rounded,
        tone: _ActionTone.brass,
        filled: true,
        busy: _busy,
        onPressed: () => _accept(context),
      );
    }
    if (booking.status == 'confirmed') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  label: l10n.markDone,
                  icon: Icons.check_rounded,
                  tone: _ActionTone.moss,
                  filled: true,
                  busy: _busy,
                  onPressed: () => _set(context, 'completed'),
                ),
              ),
              const SizedBox(width: AppSpace.xs),
              Expanded(
                child: _ActionButton(
                  label: l10n.markNoShow,
                  icon: Icons.person_off_rounded,
                  tone: _ActionTone.brass,
                  busy: _busy,
                  onPressed: () => _set(context, 'no_show', confirm: true),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          _ActionButton(
            label: l10n.cancelBooking,
            icon: Icons.close_rounded,
            tone: _ActionTone.clay,
            busy: _busy,
            onPressed: () => _set(context, 'cancelled', confirm: true),
          ),
        ],
      );
    }
    if (booking.status == 'completed') {
      return _ActionButton(
        label: l10n.markPending,
        icon: Icons.undo_rounded,
        tone: _ActionTone.brass,
        busy: _busy,
        onPressed: () => _set(context, 'confirmed'),
      );
    }
    return const SizedBox.shrink();
  }

  Future<void> _accept(BuildContext context) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final next = await ref
          .read(employeeRepositoryProvider)
          .accept(booking.id);
      buzz();
      ref.invalidate(myBookingsProvider);
      widget.onUpdated?.call(next);
    } on ApiException catch (error) {
      if (!context.mounted) return;
      showSbToast(context, apiErrorText(l10n, error), kind: SbToastKind.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _set(
    BuildContext context,
    String status, {
    bool confirm = false,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    final next = await changeBookingStatus(
      context,
      ref,
      id: booking.id,
      status: status,
      confirm: confirm,
    );
    if (next != null) widget.onUpdated?.call(next);
    if (mounted) setState(() => _busy = false);
  }
}

enum _ActionTone { brass, moss, clay }

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.tone,
    required this.onPressed,
    this.filled = false,
    this.busy = false,
  });

  final String label;
  final IconData icon;
  final _ActionTone tone;
  final VoidCallback onPressed;
  final bool filled;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tone = switch (this.tone) {
      _ActionTone.brass => colors.brass,
      _ActionTone.moss => colors.moss,
      _ActionTone.clay => colors.clay,
    };
    final onFill = this.tone == _ActionTone.moss &&
            Theme.of(context).brightness == Brightness.light
        ? colors.bone
        : colors.ink;
    final foreground = filled ? onFill : tone;
    final radius = BorderRadius.circular(AppRadius.control);
    return Semantics(
      button: true,
      enabled: !busy,
      label: label,
      child: Material(
        color: filled ? tone : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: tone, width: 1.5),
        ),
        child: InkWell(
          onTap: busy ? null : onPressed,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppLayout.minTarget,
              minWidth: AppLayout.minTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: foreground, size: AppType.title),
                  const SizedBox(width: AppSpace.xs),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
