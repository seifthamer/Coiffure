import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/models/salon.dart';
import '../../core/models/user_profile.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/tunis_time.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/sb_refresh.dart';
import '../../core/widgets/sb_button.dart';
import '../../core/widgets/sb_sheet.dart';
import '../../core/widgets/sb_chip.dart';
import '../../core/widgets/navigation_chrome.dart';
import '../../core/widgets/shimmer.dart';
import '../../core/widgets/sb_toast.dart';
import '../client_booking/booking_format.dart';
import '../client_booking/booking_repository.dart';
import '../employee/employee_repository.dart';
import '../employee/employee_shell.dart';
import '../staff/booking_card.dart';
import '../staff/staff_actions.dart';
import '../staff/staff_booking.dart';
import 'admin_booking_sheet.dart';
import 'admin_repository.dart';

class AdminBookingsScreen extends ConsumerStatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  ConsumerState<AdminBookingsScreen> createState() =>
      _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends ConsumerState<AdminBookingsScreen> {
  late DateTime _from = tunisToday().subtract(const Duration(days: 7));
  late DateTime _to = tunisToday().add(const Duration(days: 14));
  String? _locationId;
  String? _employeeId;
  String? _status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = BookingsQuery(
      from: isoDate(_from),
      to: isoDate(_to),
      locationId: _locationId,
      employeeId: _employeeId,
      status: _status,
    );
    final bookings = ref.watch(adminBookingsProvider(query));
    final locations = ref.watch(adminLocationsProvider);
    final team = ref.watch(teamProvider('active'));
    final language = Localizations.localeOf(context).languageCode;
    final today = isoDate(tunisToday());
    final showingToday = isoDate(_from) == today && isoDate(_to) == today;
    return Scaffold(
      appBar: StaffAppBar(title: l10n.navBookings),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.adminBookForClient,
        onPressed: () => showAdminBookingSheet(context, ref),
        child: const Icon(Icons.add_rounded),
      ),
      body: StaffPage(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpace.sm,
                AppSpace.sm,
                AppSpace.sm,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _RangeButton(
                      label: l10n.filterFrom,
                      value: formatIsoDate(isoDate(_from), language),
                      onTap: () => _pickDate(true),
                    ),
                  ),
                  const SizedBox(width: AppSpace.xs),
                  Expanded(
                    child: _RangeButton(
                      label: l10n.filterTo,
                      value: formatIsoDate(isoDate(_to), language),
                      onTap: () => _pickDate(false),
                    ),
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpace.sm,
                AppSpace.sm,
                AppSpace.sm,
                0,
              ),
              child: Row(
                children: [
                  SbChip(
                    label: l10n.dashboardToday,
                    selected: showingToday,
                    onTap: () {
                      final day = tunisToday();
                      setState(() {
                        _from = day;
                        _to = day;
                      });
                    },
                  ),
                  const SizedBox(width: AppSpace.xs),
                  SbChip(
                    label: l10n.allLabel,
                    selected: _status == null,
                    onTap: () => setState(() => _status = null),
                  ),
                  for (final status in [
                    'confirmed',
                    'completed',
                    'cancelled',
                    'no_show',
                  ]) ...[
                    const SizedBox(width: AppSpace.xs),
                    SbChip(
                      label: _statusLabel(l10n, status),
                      selected: _status == status,
                      onTap: () => setState(() => _status = status),
                    ),
                  ],
                ],
              ),
            ),
            _PlaceRow(
              locations: locations,
              team: team,
              locationId: _locationId,
              employeeId: _employeeId,
              onLocation: (id) => setState(() {
                _locationId = _locationId == id ? null : id;
              }),
              onBarber: (id) => setState(() {
                _employeeId = _employeeId == id ? null : id;
              }),
            ),
            Expanded(
              child: bookings.when(
                loading: () => const BookingRowSkeleton(),
                error: (error, _) => SbRefreshBox(
                  onRefresh: () async {
                    await holdRefresh(ref.refresh(adminBookingsProvider(query).future));
                  },
                  child: ErrorView(
                    message: apiErrorText(l10n, error),
                    onRetry: () => ref.invalidate(adminBookingsProvider(query)),
                  ),
                ),
                data: (items) {
                  final grouped = _byDay(items);
                  return SbRefresh(
                    onRefresh: () async {
                      await holdRefresh(ref.refresh(adminBookingsProvider(query).future));
                    },
                    child: ListView(
                      physics: sbRefreshPhysics,
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpace.sm,
                        0,
                        AppSpace.sm,
                        AppSpace.sm,
                      ),
                      children: [
                        if (items.isEmpty)
                          SizedBox(
                            height: MediaQuery.sizeOf(context).height * 0.42,
                            child: EmptyState(
                              title: l10n.noBookingsTitle,
                              body: l10n.noBookingsBody,
                            ),
                          )
                        else
                          for (final entry in grouped.entries) ...[
                            _DayHeading(date: entry.key, count: entry.value.length),
                            for (final booking in entry.value) ...[
                              BookingCard(
                                booking: booking,
                                onTap: () => context.push(
                                  '/admin/order',
                                  extra: booking,
                                ),
                              ),
                              const SizedBox(height: AppSpace.sm),
                            ],
                          ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, List<StaffBooking>> _byDay(List<StaffBooking> items) {
    final grouped = <String, List<StaffBooking>>{};
    for (final booking in items) {
      grouped.putIfAbsent(booking.date, () => []).add(booking);
    }
    final dates = grouped.keys.toList()..sort();
    return {for (final date in dates) date: grouped[date]!};
  }

  String _statusLabel(AppLocalizations l10n, String status) {
    return switch (status) {
      'completed' => l10n.statusCompleted,
      'cancelled' => l10n.statusCancelled,
      'no_show' => l10n.statusNoShow,
      _ => l10n.statusConfirmed,
    };
  }

  Future<void> _pickDate(bool start) async {
    final today = tunisToday();
    final picked = await showDatePicker(
      context: context,
      initialDate: start ? _from : _to,
      firstDate: today.subtract(const Duration(days: 365)),
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked == null) return;
    final day = DateTime(picked.year, picked.month, picked.day);
    setState(() {
      if (start) {
        _from = day;
        if (_to.isBefore(_from)) _to = _from;
      } else {
        _to = day;
        if (_from.isAfter(_to)) _from = _to;
      }
    });
  }
}

class _RangeButton extends StatelessWidget {
  const _RangeButton({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        side: BorderSide(color: colors.brass.withValues(alpha: 0.55)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppLayout.minTarget),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpace.sm,
              vertical: AppSpace.xs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceRow extends StatelessWidget {
  const _PlaceRow({
    required this.locations,
    required this.team,
    required this.locationId,
    required this.employeeId,
    required this.onLocation,
    required this.onBarber,
  });

  final AsyncValue<List<Salon>> locations;
  final AsyncValue<List<UserProfile>> team;
  final String? locationId;
  final String? employeeId;
  final ValueChanged<String> onLocation;
  final ValueChanged<String> onBarber;

  @override
  Widget build(BuildContext context) {
    final salons = locations.asData?.value ?? const <Salon>[];
    final people = team.asData?.value ?? const <UserProfile>[];
    if (salons.isEmpty && people.isEmpty) return const SizedBox.shrink();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpace.sm,
        AppSpace.sm,
        AppSpace.sm,
        0,
      ),
      child: Row(
        children: [
          for (final salon in salons) ...[
            SbChip(
              label: salon.name,
              selected: locationId == salon.id,
              onTap: () => onLocation(salon.id),
            ),
            const SizedBox(width: AppSpace.xs),
          ],
          for (final person in people) ...[
            SbChip(
              label: person.fullName,
              selected: employeeId == person.id,
              onTap: () => onBarber(person.id),
            ),
            const SizedBox(width: AppSpace.xs),
          ],
        ],
      ),
    );
  }
}

class _DayHeading extends StatelessWidget {
  const _DayHeading({required this.date, required this.count});

  final String date;
  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final language = Localizations.localeOf(context).languageCode;
    final parsed = DateTime.tryParse(date);
    final isToday = date == isoDate(tunisToday());
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        top: AppSpace.md,
        bottom: AppSpace.xs,
      ),
      child: Row(
        children: [
          Container(
            width: AppSpace.xxl,
            height: AppSpace.xxl,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: AppPalette.goldGradient,
              borderRadius: BorderRadius.circular(AppRadius.control),
            ),
            child: Text(
              parsed == null ? '' : '${parsed.day}',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: colors.ink),
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isToday ? l10n.dashboardToday : formatIsoDate(date, language),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (isToday)
                  Text(
                    formatIsoDate(date, language),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Text(
            '$count',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(color: colors.brass),
          ),
        ],
      ),
    );
  }
}

class AdminBookingEditSheet extends ConsumerStatefulWidget {
  const AdminBookingEditSheet({
    required this.booking,
    required this.query,
    super.key,
  });

  final StaffBooking booking;
  final BookingsQuery query;

  @override
  ConsumerState<AdminBookingEditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends ConsumerState<AdminBookingEditSheet> {
  late String _employeeId = widget.booking.employeeId;
  late String _date = widget.booking.date;
  String? _time;
  var _saving = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final team = ref.watch(teamProvider('active'));
    final slots = ref.watch(
      slotsProvider(
        SlotQuery(
          locationId: widget.booking.locationId,
          employeeId: _employeeId,
          date: _date,
          serviceIds: widget.booking.serviceIds,
        ),
      ),
    );
    return SbSheet(
      title: l10n.editBooking,
      hint: widget.booking.clientLabel,
      children: [
          Text(
            '${formatIsoDate(widget.booking.date, Localizations.localeOf(context).languageCode)} · ${widget.booking.startTime}–${widget.booking.endTime}',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          Text(
            '${widget.booking.locationName} · ${widget.booking.employeeName}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            serviceNames(
              widget.booking.services,
              Localizations.localeOf(context).languageCode,
            ),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpace.sm),
          Text(l10n.changeBarber),
          team.maybeWhen(
            data: (items) => Wrap(
              spacing: AppSpace.xs,
              children: [
                for (final person in items.where(
                  (item) =>
                      item.locationIds.contains(widget.booking.locationId),
                ))
                  SbChip(
                    label: person.fullName,
                    selected: person.id == _employeeId,
                    onTap: () => setState(() => _employeeId = person.id),
                  ),
              ],
            ),
            orElse: () => const SizedBox.shrink(),
          ),
          TextButton(
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: DateTime.tryParse(_date) ?? DateTime.now(),
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 60)),
              );
              if (picked == null) return;
              setState(() => _date = isoDate(picked));
            },
            child: Text('${l10n.reschedule} $_date'),
          ),
          slots.maybeWhen(
            data: (times) => Wrap(
              spacing: AppSpace.xs,
              children: [
                for (final time in times)
                  SbChip(
                    label: time,
                    selected: time == (_time ?? widget.booking.startTime),
                    onTap: () => setState(() => _time = time),
                  ),
              ],
            ),
            orElse: () => const SizedBox.shrink(),
          ),
          const SizedBox(height: AppSpace.sm),
          SbButton(
            label: l10n.save,
            loading: _saving,
            onPressed: _saving ? null : _save,
          ),
          const SizedBox(height: AppSpace.xs),
          SbButton(
            label: l10n.cancelBooking,
            variant: SbButtonVariant.secondary,
            onPressed: () => _save(cancel: true),
          ),
      ],
    );
  }

  Future<void> _save({bool cancel = false}) async {
    final l10n = AppLocalizations.of(context);
    if (cancel) {
      final ok = await confirmAction(context, title: l10n.confirmStatus);
      if (!ok || !mounted) return;
    }
    setState(() => _saving = true);
    try {
      final next = await ref
          .read(adminRepositoryProvider)
          .updateBooking(
            widget.booking.id,
            employeeId: _employeeId.isEmpty ? null : _employeeId,
            date: _date,
            startTime: _time,
            status: cancel ? 'cancelled' : null,
          );
      buzz();
      ref.invalidate(adminBookingsProvider);
      ref.invalidate(dashboardProvider);
      if (!mounted) return;
      Navigator.pop(context, next);
    } on ApiException catch (error) {
      if (!mounted) return;
      showSbToast(context, apiErrorText(l10n, error), kind: SbToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
