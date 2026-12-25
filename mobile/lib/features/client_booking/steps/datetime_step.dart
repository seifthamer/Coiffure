import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/tunis_time.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/sb_refresh.dart';
import '../../../core/widgets/shimmer.dart';
import '../booking_flow.dart';
import '../booking_format.dart';
import '../booking_repository.dart';
import '../salon_hours.dart';
import '../widgets/time_chip.dart';
import 'barber_step.dart';

class DateTimeStep extends ConsumerWidget {
  const DateTimeStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final draft = ref.watch(bookingFlowProvider);
    final salon = draft.salon;
    final date = draft.date ?? isoDate(tunisToday());
    final barberId = draft.barber?.id;
    if (salon == null || draft.services.isEmpty || barberId == null) {
      return const SizedBox.shrink();
    }
    final query = SlotQuery(
      locationId: salon.id,
      employeeId: barberId,
      date: date,
      serviceIds: draft.services.map((service) => service.id).toList(),
    );
    final colors = context.colors;
    final slots = ref.watch(slotsProvider(query));
    final days = upcomingDays();
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return SbRefresh(
      onRefresh: () async {
        await holdRefresh(ref.refresh(slotsProvider(query).future));
      },
      child: ListView(
        physics: sbRefreshPhysics,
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
          Text(l10n.dayLabel, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpace.xs),
          SizedBox(
            height: 88 * scale.clamp(1, 1.4),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: days.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpace.xs),
              itemBuilder: (context, index) {
                final day = days[index];
                final value = isoDate(day);
                return _DayChip(
                  weekday: formatWeekday(day, language),
                  day: formatMonthDay(day, language),
                  selected: value == date,
                  onTap: () =>
                      ref.read(bookingFlowProvider.notifier).selectDate(value),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(l10n.timeLabel, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpace.xs),
          Text(
            l10n.openScheduleHint,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            l10n.visitBusyHint(draft.totalDuration),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpace.xs),
          Row(
            children: [
              _Legend(color: colors.brass, label: l10n.freeSlot),
              const SizedBox(width: AppSpace.sm),
              _Legend(color: colors.mist, label: l10n.reservedSlot),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          slots.when(
            loading: () => const _SlotSkeleton(),
            error: (error, _) => ErrorView(
              message: apiErrorText(l10n, error),
              onRetry: () => ref.invalidate(slotsProvider(query)),
            ),
            data: (times) {
              final open = times.toSet();
              final selected = draft.startTime;
              if (selected != null && !open.contains(selected)) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!context.mounted) return;
                  if (ref.read(bookingFlowProvider).startTime == selected) {
                    ref.read(bookingFlowProvider.notifier).releaseTime();
                  }
                });
              }
              final day = _dateOf(date);
              final hours = day == null ? null : hoursOn(salon, day);
              if (hours == null || hours.closed) {
                return EmptyState(
                  title: l10n.closedDay,
                  body: l10n.noSlotsBody,
                  icon: Icons.event_busy_outlined,
                );
              }
              final grid = dayTimes(
                open: hours.open,
                close: hours.close,
                durationMin: draft.totalDuration,
              );
              if (grid.isEmpty) {
                return EmptyState(
                  title: l10n.noSlotsTitle,
                  body: l10n.noSlotsBody,
                  icon: Icons.event_busy_outlined,
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${hours.open} – ${hours.close}',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppSpace.sm),
                  _TimeGrid(
                    times: grid,
                    open: open,
                    selected: open.contains(draft.startTime)
                        ? draft.startTime
                        : null,
                    onTap: (time) =>
                        ref.read(bookingFlowProvider.notifier).selectTime(time),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppSpace.sm,
          height: AppSpace.sm,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpace.xs),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.weekday,
    required this.day,
    required this.selected,
    required this.onTap,
  });

  final String weekday;
  final String day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.control);
    return Material(
      color: colors.surface.withValues(alpha: 0),
      borderRadius: radius,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: selected ? AppPalette.goldGradient : null,
          color: selected ? null : colors.surface,
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: 88,
              minHeight: AppLayout.minTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.xs,
                vertical: AppSpace.xs,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    weekday,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: selected ? colors.ink : colors.text,
                    ),
                  ),
                  Text(
                    day,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: selected ? colors.ink : colors.text,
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

class _TimeGrid extends StatelessWidget {
  const _TimeGrid({
    required this.times,
    required this.open,
    required this.selected,
    required this.onTap,
  });

  final List<String> times;
  final Set<String> open;
  final String? selected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = scale >= 1.3 || constraints.maxWidth < 320 ? 3 : 4;
        const gap = AppSpace.xs;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final time in times)
              SizedBox(
                width: width,
                child: TimeChip(
                  time: time,
                  selected: time == selected,
                  enabled: open.contains(time),
                  onTap: () => onTap(time),
                ),
              ),
          ],
        );
      },
    );
  }
}

DateTime? _dateOf(String iso) {
  final parts = iso.split('-');
  if (parts.length != 3) return null;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null) return null;
  return DateTime(year, month, day);
}

String _hhmm(int minutes) {
  final hour = (minutes ~/ 60).toString().padLeft(2, '0');
  final minute = (minutes % 60).toString().padLeft(2, '0');
  return '$hour:$minute';
}

/// Every start inside the salon's working window. 00:00 close is midnight.
List<String> dayTimes({
  required String open,
  required String close,
  required int durationMin,
  int stepMin = 15,
}) {
  final start = minutesOf(open);
  final end = closingMinutes(open, close);
  final duration = durationMin < 5 ? 15 : durationMin;
  final step = stepMin < 5 ? 15 : stepMin;
  if (start < 0 || end <= start) return const [];
  final times = <String>[];
  for (var cursor = start; cursor + duration <= end; cursor += step) {
    times.add(_hhmm(cursor));
  }
  return times;
}

class _SlotSkeleton extends StatelessWidget {
  const _SlotSkeleton();

  @override
  Widget build(BuildContext context) {
    return const TimeChipGridSkeleton();
  }
}
