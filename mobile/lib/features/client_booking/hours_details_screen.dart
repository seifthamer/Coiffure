import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/models/salon.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/tunis_time.dart';
import '../../core/widgets/sb_refresh.dart';
import '../auth/auth_repository.dart';
import 'salon_hours.dart';

class HoursDetailsScreen extends ConsumerWidget {
  const HoursDetailsScreen({required this.salon, super.key});

  final Salon salon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final today = tunisNow().weekday % 7;
    final shown = _shown(ref);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.hoursDetailsTitle)),
      body: ResponsiveCenter(
        child: SbRefresh(
          onRefresh: () async {
            await holdRefresh(ref.refresh(salonsProvider.future));
          },
          child: ListView(
            physics: sbRefreshPhysics,
            padding: const EdgeInsetsDirectional.only(bottom: AppSpace.lg),
            children: [
              _HoursHero(salon: shown),
              const SizedBox(height: AppSpace.md),
              Text(
                l10n.weekSchedule,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpace.xs),
              for (final day in weekDayOrder) ...[
                _DayTicket(
                  name: _weekdayName(language, day),
                  today: day == today,
                  hour: _hourFor(shown, day),
                ),
                if (day != weekDayOrder.last)
                  const SizedBox(height: AppSpace.xs),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Salon _shown(WidgetRef ref) {
    final items = ref.watch(salonsProvider).asData?.value;
    if (items == null) return salon;
    for (final item in items) {
      if (item.id == salon.id) return item;
    }
    return salon;
  }
}

class _HoursHero extends StatelessWidget {
  const _HoursHero({required this.salon});

  final Salon salon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final now = tunisNow();
    final today = hoursToday(salon);
    final shift = today != null && !today.closed ? today : null;
    final open = isOpenNow(salon);
    final openMinutes = shift == null ? -1 : minutesOf(shift.open);
    final closeMinutes = shift == null
        ? -1
        : _shiftEnd(shift.open, shift.close);
    final statusColor = open ? colors.moss : colors.clay;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.ink,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpace.md,
          AppSpace.md,
          AppSpace.md,
          AppSpace.lg,
        ),
        child: Column(
          children: [
            Text(
              salon.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: AppPalette.boneLight),
            ),
            if (salon.city.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpace.xs / 2),
              Text(
                salon.city,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppPalette.boneLight.withValues(alpha: 0.72),
                ),
              ),
            ],
            const SizedBox(height: AppSpace.md),
            LayoutBuilder(
              builder: (context, constraints) {
                final size = (constraints.maxWidth * 0.72).clamp(168.0, 240.0);
                return SizedBox.square(
                  dimension: size,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: Size.square(size),
                        painter: _ShiftDialPainter(
                          openMinutes: openMinutes,
                          closeMinutes: closeMinutes,
                          nowMinutes: now.hour * 60 + now.minute,
                          openNow: open,
                          brass: colors.brass,
                          bone: AppPalette.boneLight,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(size * 0.22),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: shift == null
                              ? Text(
                                  l10n.closedDay,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(color: AppPalette.boneLight),
                                )
                              : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      shift.open,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.copyWith(
                                            color: AppPalette.boneLight,
                                          ),
                                    ),
                                    const SizedBox(height: AppSpace.xs),
                                    DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: colors.brass,
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.chip,
                                        ),
                                      ),
                                      child: const SizedBox(
                                        width: AppSpace.lg,
                                        height: 2,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpace.xs),
                                    Text(
                                      shift.close,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(
                                            color: AppPalette.boneLight,
                                          ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpace.md),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: _StatusPill(
                label: open ? l10n.openNow : l10n.closedNow,
                color: statusColor,
              ),
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              _statusLine(l10n, salon, now),
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: AppPalette.boneLight),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayTicket extends StatelessWidget {
  const _DayTicket({
    required this.name,
    required this.today,
    required this.hour,
  });

  final String name;
  final bool today;
  final OpeningHour? hour;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final day = hour;
    final closed = day == null || day.closed;
    final openMinutes = day == null || day.closed ? 0 : minutesOf(day.open);
    final closeMinutes = day == null || day.closed
        ? 0
        : _shiftEnd(day.open, day.close);
    final value = day == null || day.closed
        ? l10n.closedDay
        : '${day.open} – ${day.close}';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: today ? colors.brass.withValues(alpha: 0.14) : colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(
          color: today ? colors.brass : colors.mist,
          width: today ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpace.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                if (today) ...[
                  const SizedBox(width: AppSpace.xs),
                  Flexible(child: _TodayChip(label: l10n.todayLabel)),
                ],
              ],
            ),
            const SizedBox(height: AppSpace.xs / 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: closed ? colors.clay : colors.text,
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            _HoursBar(
              closed: closed,
              openMinutes: openMinutes,
              closeMinutes: closeMinutes,
              emphasized: today && !closed,
            ),
          ],
        ),
      ),
    );
  }
}

class _HoursBar extends StatelessWidget {
  const _HoursBar({
    required this.closed,
    required this.openMinutes,
    required this.closeMinutes,
    required this.emphasized,
  });

  final bool closed;
  final int openMinutes;
  final int closeMinutes;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final start = closed ? 0.0 : (openMinutes / (24 * 60)).clamp(0.0, 1.0);
    final end = closed ? 0.0 : (closeMinutes / (24 * 60)).clamp(0.0, 1.0);
    final span = math.max(0.0, end - start);
    return SizedBox(
      height: AppSpace.xs,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return Stack(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.mist,
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                ),
                child: const SizedBox.expand(),
              ),
              if (!closed && span > 0)
                PositionedDirectional(
                  start: start * width,
                  width: math.max(span * width, AppSpace.xs),
                  top: 0,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: emphasized
                          ? colors.brass
                          : colors.brass.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _TodayChip extends StatelessWidget {
  const _TodayChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.brass,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpace.xs,
          vertical: 2,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: colors.ink),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpace.sm,
          vertical: AppSpace.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: const SizedBox.square(dimension: AppSpace.xs),
            ),
            const SizedBox(width: AppSpace.xs),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShiftDialPainter extends CustomPainter {
  const _ShiftDialPainter({
    required this.openMinutes,
    required this.closeMinutes,
    required this.nowMinutes,
    required this.openNow,
    required this.brass,
    required this.bone,
  });

  final int openMinutes;
  final int closeMinutes;
  final int nowMinutes;
  final bool openNow;
  final Color brass;
  final Color bone;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final stroke = size.width * 0.055;
    final radius = size.width / 2 - stroke;
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = bone.withValues(alpha: 0.18);
    canvas.drawCircle(center, radius, track);
    canvas.drawCircle(
      center,
      radius - stroke * 1.6,
      Paint()..color = bone.withValues(alpha: 0.06),
    );

    if (openMinutes >= 0 && closeMinutes > openMinutes) {
      final start = -math.pi / 2 + (openMinutes / (24 * 60)) * math.pi * 2;
      final sweep = ((closeMinutes - openMinutes) / (24 * 60)) * math.pi * 2;
      final arc = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = brass;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep.clamp(0, math.pi * 2),
        false,
        arc,
      );
    }

    if (!openNow) return;
    final angle = -math.pi / 2 + (nowMinutes / (24 * 60)) * math.pi * 2;
    final dot =
        center + Offset(math.cos(angle) * radius, math.sin(angle) * radius);
    canvas.drawCircle(dot, stroke * 0.85, Paint()..color = bone);
    canvas.drawCircle(dot, stroke * 0.45, Paint()..color = brass);
  }

  @override
  bool shouldRepaint(covariant _ShiftDialPainter oldDelegate) {
    return oldDelegate.openMinutes != openMinutes ||
        oldDelegate.closeMinutes != closeMinutes ||
        oldDelegate.nowMinutes != nowMinutes ||
        oldDelegate.openNow != openNow ||
        oldDelegate.brass != brass ||
        oldDelegate.bone != bone;
  }
}

int _shiftEnd(String open, String close) {
  final start = minutesOf(open);
  final end = closingMinutes(open, close);
  if (start < 0 || end < 0) return -1;
  if (end <= start) return end + 24 * 60;
  return end;
}

OpeningHour? _hourFor(Salon salon, int day) {
  for (final hour in salon.openingHours) {
    if (hour.day == day) return hour;
  }
  return null;
}

String _statusLine(AppLocalizations l10n, Salon salon, DateTime now) {
  final hour = hoursToday(salon);
  if (hour == null || hour.closed) return l10n.closedToday;
  if (isOpenAt(salon, now)) return l10n.openUntil(hour.close);
  final open = minutesOf(hour.open);
  final nowMin = now.hour * 60 + now.minute;
  if (open > nowMin) return l10n.opensAt(hour.open);
  return l10n.closedToday;
}

String _weekdayName(String language, int day) {
  return DateFormat.EEEE(
    language,
  ).format(DateTime(2023, 1, 1).add(Duration(days: day)));
}
