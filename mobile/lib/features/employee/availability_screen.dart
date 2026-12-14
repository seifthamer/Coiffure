import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/models/salon.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/tunis_time.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/navigation_chrome.dart';
import '../../core/widgets/sb_button.dart';
import '../../core/widgets/sb_prompt.dart';
import '../../core/widgets/sb_text_field.dart';
import '../../core/widgets/sb_card.dart';
import '../../core/widgets/sb_chip.dart';
import '../../core/widgets/sb_refresh.dart';
import '../../core/widgets/sb_toast.dart';
import '../../core/widgets/shimmer.dart';
import '../auth/auth_controller.dart';
import '../auth/auth_repository.dart';
import '../client_booking/booking_format.dart';
import '../client_booking/salon_hours.dart';
import '../staff/staff_actions.dart';
import '../staff/staff_booking.dart';
import 'availability_rules.dart';
import 'employee_repository.dart';
import 'employee_shell.dart';

class AvailabilityScreen extends ConsumerStatefulWidget {
  const AvailabilityScreen({super.key});

  @override
  ConsumerState<AvailabilityScreen> createState() => _AvailabilityScreenState();
}

class _AvailabilityScreenState extends ConsumerState<AvailabilityScreen> {
  String? _locationId;
  List<_DayDraft>? _days;
  var _saving = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final user = ref.watch(authControllerProvider).user;
    final salons = ref.watch(salonsProvider);
    final availability = ref.watch(myAvailabilityProvider);
    final timeOff = ref.watch(myTimeOffProvider);
    return Scaffold(
      appBar: StaffAppBar(title: l10n.navAvailability),
      body: StaffPage(
        child: salons.when(
          loading: () => const SettingsTileSkeleton(),
          error: (error, _) => ErrorView(
            message: apiErrorText(l10n, error),
            onRetry: () => ref.invalidate(salonsProvider),
          ),
          data: (allSalons) {
            final mine = _mine(allSalons, user?.locationIds ?? const []);
            if (mine.isEmpty) {
              return EmptyState(title: l10n.noSalons, body: l10n.noSalonsBody);
            }
            _locationId ??= mine.first.id;
            final salon = mine.firstWhere(
              (item) => item.id == _locationId,
              orElse: () => mine.first,
            );
            return availability.when(
              loading: () => const SettingsTileSkeleton(),
              error: (error, _) => ErrorView(
                message: apiErrorText(l10n, error),
                onRetry: () => ref.invalidate(myAvailabilityProvider),
              ),
              data: (rows) {
                _days ??= _drafts(rows, salon);
                final days = _days!;
                final monday = _day(days, 1);
                final mondayHour = _hour(salon, 1);
                final canCopy =
                    monday != null &&
                    validateShifts(
                          monday.ranges,
                          mondayHour,
                          open: monday.open,
                        ) ==
                        null &&
                    monday.open;
                return SbRefresh(
                  onRefresh: _reload,
                  child: ListView(
                    physics: sbRefreshPhysics,
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpace.sm,
                      AppSpace.sm,
                      AppSpace.sm,
                      AppSpace.lg,
                    ),
                    children: [
                      Text(
                        l10n.shiftHint,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      if (mine.length > 1) ...[
                        const SizedBox(height: AppSpace.sm),
                        Wrap(
                          spacing: AppSpace.xs,
                          runSpacing: AppSpace.xs,
                          children: [
                            for (final item in mine)
                              SbChip(
                                label: item.name,
                                selected: item.id == salon.id,
                                onTap: () => setState(() {
                                  _locationId = item.id;
                                  _days = _drafts(rows, item);
                                }),
                              ),
                          ],
                        ),
                      ],
                      for (final day in days) ...[
                        const SizedBox(height: AppSpace.sm),
                        _DayCard(
                          day: day,
                          salonHour: _hour(salon, day.weekday),
                          language: language,
                          onChanged: () => setState(() {}),
                        ),
                      ],
                      const SizedBox(height: AppSpace.md),
                      SbButton(
                        label: l10n.copyWeek,
                        variant: SbButtonVariant.secondary,
                        onPressed: canCopy
                            ? () => _copyMonday(days, salon)
                            : null,
                      ),
                      const SizedBox(height: AppSpace.xs),
                      SbButton(
                        label: l10n.save,
                        loading: _saving,
                        onPressed: _saving ? null : () => _save(context, salon),
                      ),
                      const SizedBox(height: AppSpace.lg),
                      Text(
                        l10n.dayOffTitle,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      timeOff.when(
                        loading: () => const SettingsTileSkeleton(),
                        error: (error, _) => ErrorView(
                          message: apiErrorText(l10n, error),
                          onRetry: () => ref.invalidate(myTimeOffProvider),
                        ),
                        data: (offs) => Column(
                          children: [
                            if (offs.isEmpty)
                              Padding(
                                padding: const EdgeInsetsDirectional.symmetric(
                                  vertical: AppSpace.sm,
                                ),
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Text(l10n.noTimeOff),
                                ),
                              )
                            else
                              for (final off in offs)
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    formatIsoDate(off.date, language),
                                  ),
                                  subtitle: off.note.isEmpty
                                      ? null
                                      : Text(off.note),
                                  trailing: IconButton(
                                    tooltip: l10n.delete,
                                    onPressed: () => _deleteOff(context, off),
                                    icon: const Icon(Icons.delete_outline),
                                    constraints: const BoxConstraints(
                                      minWidth: AppLayout.minTarget,
                                      minHeight: AppLayout.minTarget,
                                    ),
                                  ),
                                ),
                            SbButton(
                              label: l10n.addDayOff,
                              variant: SbButtonVariant.secondary,
                              onPressed: () => _addOff(context, offs),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _reload() async {
    if (_saving) return;
    setState(() => _days = null);
    final salons = ref.refresh(salonsProvider.future);
    final availability = ref.refresh(myAvailabilityProvider.future);
    final timeOff = ref.refresh(myTimeOffProvider.future);
    await salons;
    await availability;
    await timeOff;
  }

  List<Salon> _mine(List<Salon> salons, List<String> ids) {
    if (ids.isEmpty) return salons;
    final mine = salons.where((salon) => ids.contains(salon.id)).toList();
    return mine.isEmpty ? salons : mine;
  }

  OpeningHour? _hour(Salon salon, int weekday) {
    for (final hour in salon.openingHours) {
      if (hour.day == weekday) return hour;
    }
    return null;
  }

  _DayDraft? _day(List<_DayDraft> days, int weekday) {
    for (final day in days) {
      if (day.weekday == weekday) return day;
    }
    return null;
  }

  List<_DayDraft> _drafts(List<DayAvailability> rows, Salon salon) {
    return [
      for (final weekday in weekDayOrder)
        _DayDraft(
          weekday: weekday,
          ranges: _hour(salon, weekday)?.closed == true
              ? const []
              : rows
                    .where(
                      (row) =>
                          row.locationId == salon.id && row.weekday == weekday,
                    )
                    .expand((row) => row.ranges)
                    .toList(),
        ),
    ];
  }

  void _copyMonday(List<_DayDraft> days, Salon salon) {
    final monday = _day(days, 1);
    if (monday == null) return;
    setState(() {
      for (final day in days) {
        if (day.weekday == 1) continue;
        final hour = _hour(salon, day.weekday);
        if (hour == null || hour.closed) continue;
        final clipped = clipToSalon(monday.ranges, hour);
        day.open = clipped.isNotEmpty;
        day.ranges
          ..clear()
          ..addAll(clipped);
      }
    });
  }

  String _problemText(AppLocalizations l10n, ShiftProblem problem) {
    return switch (problem) {
      ShiftProblem.order => l10n.rangeOrder,
      ShiftProblem.overlap => l10n.rangesOverlap,
      ShiftProblem.outside => l10n.shiftOutside,
      ShiftProblem.missing => l10n.shiftMissing,
    };
  }

  Future<void> _save(BuildContext context, Salon salon) async {
    final l10n = AppLocalizations.of(context);
    final days = _days;
    if (days == null) return;
    for (final day in days) {
      final problem = validateShifts(
        day.ranges,
        _hour(salon, day.weekday),
        open: day.open,
      );
      if (problem != null) {
        showSbToast(
          context,
          _problemText(l10n, problem),
          kind: SbToastKind.warning,
        );
        return;
      }
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(employeeRepositoryProvider)
          .saveAvailability(
            locationId: salon.id,
            days: [
              for (final day in days)
                if (day.open && day.ranges.isNotEmpty)
                  {
                    'weekday': day.weekday,
                    'ranges': sortedShifts(
                      day.ranges,
                    ).map((range) => range.toJson()).toList(),
                  },
            ],
          );
      buzz();
      ref.invalidate(myAvailabilityProvider);
      if (!context.mounted) return;
      showSbToast(context, l10n.saved, kind: SbToastKind.success);
    } on ApiException catch (error) {
      if (!context.mounted) return;
      showSbToast(context, apiErrorText(l10n, error), kind: SbToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _addOff(BuildContext context, List<DayOff> offs) async {
    final l10n = AppLocalizations.of(context);
    final today = tunisToday();
    final picked = await showDatePicker(
      context: context,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
      initialDate: today,
    );
    if (picked == null || !context.mounted) return;
    final date = isoDate(DateTime(picked.year, picked.month, picked.day));
    if (offs.any((off) => off.date == date)) {
      showSbToast(context, l10n.dayOffTaken, kind: SbToastKind.warning);
      return;
    }
    final note = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => SbPrompt(
        icon: Icons.event_busy_rounded,
        title: l10n.addDayOff,
        confirmLabel: l10n.save,
        cancelLabel: l10n.cancel,
        child: SbTextField(controller: note, label: l10n.noteLabel),
      ),
    );
    final raw = note.text.trim();
    final written = raw.length > 200 ? raw.substring(0, 200) : raw;
    note.dispose();
    if (ok != true || !context.mounted) return;
    try {
      await ref
          .read(employeeRepositoryProvider)
          .addTimeOff(date: date, note: written);
      ref.invalidate(myTimeOffProvider);
      buzz();
    } on ApiException catch (error) {
      if (!context.mounted) return;
      showSbToast(context, apiErrorText(l10n, error), kind: SbToastKind.error);
    }
  }

  Future<void> _deleteOff(BuildContext context, DayOff off) async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirmAction(context, title: l10n.confirmDelete);
    if (!ok || !context.mounted) return;
    try {
      await ref.read(employeeRepositoryProvider).deleteTimeOff(off.id);
      ref.invalidate(myTimeOffProvider);
      buzz();
    } on ApiException catch (error) {
      if (!context.mounted) return;
      showSbToast(context, apiErrorText(l10n, error), kind: SbToastKind.error);
    }
  }
}

class _DayDraft {
  _DayDraft({required this.weekday, required List<TimeRange> ranges})
    : open = ranges.isNotEmpty,
      ranges = [...ranges];

  final int weekday;
  bool open;
  List<TimeRange> ranges;
}

class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.day,
    required this.salonHour,
    required this.language,
    required this.onChanged,
  });

  final _DayDraft day;
  final OpeningHour? salonHour;
  final String language;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final salonClosed = salonHour == null || salonHour!.closed;
    final problem = validateShifts(
      day.ranges,
      salonHour,
      open: day.open && !salonClosed,
    );
    final full = suggestedShifts(salonHour, split: false);
    final split = suggestedShifts(salonHour, split: true);
    final canSplit = split.length > 1;
    final name = DateFormat.EEEE(
      language,
    ).format(DateTime(2023, 1, 1).add(Duration(days: day.weekday)));
    return SbCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              if (!salonClosed)
                Switch(
                  value: day.open,
                  onChanged: (value) {
                    day.open = value;
                    if (value && day.ranges.isEmpty) {
                      day.ranges = [...suggestedShifts(salonHour, split: true)];
                    }
                    onChanged();
                  },
                ),
            ],
          ),
          Text(
            salonClosed
                ? l10n.salonClosedDay
                : l10n.salonHoursLine('${salonHour!.open}–${salonHour!.close}'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (!salonClosed && day.open) ...[
            const SizedBox(height: AppSpace.sm),
            if (problem == null)
              Text(
                l10n.clientsCanBook(hoursLabel(sortedShifts(day.ranges))),
                style: Theme.of(context).textTheme.bodyMedium,
              )
            else
              Text(
                switch (problem) {
                  ShiftProblem.order => l10n.rangeOrder,
                  ShiftProblem.overlap => l10n.rangesOverlap,
                  ShiftProblem.outside => l10n.shiftOutside,
                  ShiftProblem.missing => l10n.shiftMissing,
                },
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: colors.clay),
              ),
            const SizedBox(height: AppSpace.sm),
            for (var index = 0; index < day.ranges.length; index += 1) ...[
              _ShiftRow(
                range: day.ranges[index],
                onStart: (value) {
                  day.ranges[index] = TimeRange(
                    start: value,
                    end: day.ranges[index].end,
                  );
                  onChanged();
                },
                onEnd: (value) {
                  day.ranges[index] = TimeRange(
                    start: day.ranges[index].start,
                    end: value,
                  );
                  onChanged();
                },
                onRemove: () {
                  day.ranges.removeAt(index);
                  if (day.ranges.isEmpty) day.open = false;
                  onChanged();
                },
              ),
              const SizedBox(height: AppSpace.xs),
            ],
            Wrap(
              spacing: AppSpace.xs,
              runSpacing: AppSpace.xs,
              children: [
                SbChip(
                  label: l10n.shiftFull,
                  selected: sameShifts(sortedShifts(day.ranges), full),
                  onTap: () {
                    day.ranges = [...full];
                    day.open = full.isNotEmpty;
                    onChanged();
                  },
                ),
                if (canSplit)
                  SbChip(
                    label: l10n.shiftSplit,
                    selected: sameShifts(sortedShifts(day.ranges), split),
                    onTap: () {
                      day.ranges = [...split];
                      day.open = true;
                      onChanged();
                    },
                  ),
                if (day.ranges.length < 3 &&
                    nextShift(day.ranges, salonHour) != null)
                  SbChip(
                    label: l10n.addRange,
                    selected: false,
                    onTap: () {
                      final next = nextShift(day.ranges, salonHour);
                      if (next == null) return;
                      day.ranges = sortedShifts([...day.ranges, next]);
                      onChanged();
                    },
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ShiftRow extends StatelessWidget {
  const _ShiftRow({
    required this.range,
    required this.onStart,
    required this.onEnd,
    required this.onRemove,
  });

  final TimeRange range;
  final ValueChanged<String> onStart;
  final ValueChanged<String> onEnd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: _TimeButton(label: range.start, onPick: onStart),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpace.xs,
          ),
          child: Text('–', style: Theme.of(context).textTheme.titleLarge),
        ),
        Expanded(
          child: _TimeButton(label: range.end, onPick: onEnd),
        ),
        IconButton(
          tooltip: l10n.removeRange,
          onPressed: onRemove,
          icon: const Icon(Icons.close),
          constraints: const BoxConstraints(
            minWidth: AppLayout.minTarget,
            minHeight: AppLayout.minTarget,
          ),
        ),
      ],
    );
  }
}

class _TimeButton extends StatelessWidget {
  const _TimeButton({required this.label, required this.onPick});

  final String label;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        side: BorderSide(color: colors.brass, width: 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.control),
        onTap: () async {
          final parts = label.split(':');
          final picked = await showTimePicker(
            context: context,
            initialTime: TimeOfDay(
              hour: int.tryParse(parts.first) ?? 9,
              minute: int.tryParse(parts.length > 1 ? parts[1] : '') ?? 0,
            ),
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(alwaysUse24HourFormat: true),
                child: child ?? const SizedBox.shrink(),
              );
            },
          );
          if (picked == null) return;
          final minutes = snapShiftMinute(picked.hour * 60 + picked.minute);
          onPick(hhmmFromMinutes(minutes));
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppLayout.minTarget),
          child: Center(
            child: Text(label, style: Theme.of(context).textTheme.titleLarge),
          ),
        ),
      ),
    );
  }
}
