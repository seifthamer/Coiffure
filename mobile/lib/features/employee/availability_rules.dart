import '../../core/models/salon.dart';
import '../../core/utils/tunis_time.dart';

class TimeRange {
  const TimeRange({required this.start, required this.end});

  final String start;
  final String end;

  @override
  bool operator ==(Object other) {
    return other is TimeRange && other.start == start && other.end == end;
  }

  @override
  int get hashCode => Object.hash(start, end);

  factory TimeRange.fromJson(Map<String, dynamic> json) {
    return TimeRange(start: '${json['start']}', end: '${json['end']}');
  }

  Map<String, String> toJson() => {'start': start, 'end': end};
}

enum RangeProblem { order, overlap }

RangeProblem? validateRanges(List<TimeRange> ranges) {
  final parsed = <({int start, int end})>[];
  for (final range in ranges) {
    final start = minutesOf(range.start);
    final end = minutesOf(range.end);
    if (start < 0 || end < 0 || start >= end) return RangeProblem.order;
    parsed.add((start: start, end: end));
  }
  parsed.sort((a, b) => a.start.compareTo(b.start));
  for (var index = 1; index < parsed.length; index += 1) {
    if (parsed[index].start < parsed[index - 1].end) {
      return RangeProblem.overlap;
    }
  }
  return null;
}

String hoursLabel(List<TimeRange> ranges) {
  return ranges.map((range) => '${range.start}–${range.end}').join(', ');
}

const shiftStepMin = 15;

String hhmmFromMinutes(int minutes) {
  final safe = minutes.clamp(0, 23 * 60 + 59);
  final hour = safe ~/ 60;
  final minute = safe % 60;
  return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

int snapShiftMinute(int minutes) {
  final snapped = (minutes / shiftStepMin).round() * shiftStepMin;
  return snapped.clamp(0, 23 * 60 + 45);
}

/// Last minute a shift may end. A midnight close stays inside a valid clock time.
int salonCloseMinutes(OpeningHour hour) {
  final close = closingMinutes(hour.open, hour.close);
  if (close >= 24 * 60) return 23 * 60 + 45;
  return close;
}

List<TimeRange> sortedShifts(List<TimeRange> ranges) {
  final copy = [...ranges];
  copy.sort(
    (left, right) => minutesOf(left.start).compareTo(minutesOf(right.start)),
  );
  return copy;
}

bool sameShifts(List<TimeRange> left, List<TimeRange> right) {
  if (left.length != right.length) return false;
  for (var index = 0; index < left.length; index += 1) {
    if (left[index].start != right[index].start ||
        left[index].end != right[index].end) {
      return false;
    }
  }
  return true;
}

/// A full salon day, or a morning and afternoon when the day is long enough.
List<TimeRange> suggestedShifts(OpeningHour? hour, {required bool split}) {
  if (hour == null || hour.closed) return const [];
  final open = snapShiftMinute(minutesOf(hour.open));
  final close = snapShiftMinute(salonCloseMinutes(hour));
  if (open < 0 || close - open < shiftStepMin) return const [];
  const breakStart = 13 * 60;
  const breakEnd = 14 * 60;
  final longEnough = open <= breakStart - 60 && close >= breakEnd + 60;
  if (split && longEnough) {
    return [
      TimeRange(start: hhmmFromMinutes(open), end: hhmmFromMinutes(breakStart)),
      TimeRange(start: hhmmFromMinutes(breakEnd), end: hhmmFromMinutes(close)),
    ];
  }
  return [
    TimeRange(start: hhmmFromMinutes(open), end: hhmmFromMinutes(close)),
  ];
}

List<TimeRange> clipToSalon(List<TimeRange> ranges, OpeningHour hour) {
  if (hour.closed) return const [];
  final open = minutesOf(hour.open);
  final close = salonCloseMinutes(hour);
  final clipped = <TimeRange>[];
  for (final range in sortedShifts(ranges)) {
    final start = minutesOf(range.start);
    final end = minutesOf(range.end);
    if (start < 0 || end < 0) continue;
    final nextStart = start < open ? open : start;
    final nextEnd = end > close ? close : end;
    if (nextEnd - nextStart < shiftStepMin) continue;
    clipped.add(
      TimeRange(
        start: hhmmFromMinutes(nextStart),
        end: hhmmFromMinutes(nextEnd),
      ),
    );
  }
  return clipped;
}

/// The next free block of at least one hour inside the salon day.
TimeRange? nextShift(List<TimeRange> ranges, OpeningHour? hour) {
  if (ranges.length >= 3 || hour == null || hour.closed) return null;
  final open = minutesOf(hour.open);
  final close = salonCloseMinutes(hour);
  if (open < 0 || close - open < 60) return null;
  var cursor = open;
  for (final range in sortedShifts(ranges)) {
    final start = minutesOf(range.start);
    final end = minutesOf(range.end);
    if (start - cursor >= 60) {
      return TimeRange(
        start: hhmmFromMinutes(cursor),
        end: hhmmFromMinutes(start),
      );
    }
    if (end > cursor) cursor = end;
  }
  if (close - cursor >= 60) {
    return TimeRange(
      start: hhmmFromMinutes(cursor),
      end: hhmmFromMinutes(close),
    );
  }
  return null;
}

enum ShiftProblem { order, overlap, outside, missing }

ShiftProblem? validateShifts(
  List<TimeRange> ranges,
  OpeningHour? salon, {
  required bool open,
}) {
  if (!open) return null;
  if (ranges.isEmpty) return ShiftProblem.missing;
  if (salon == null || salon.closed) return ShiftProblem.outside;
  final base = validateRanges(ranges);
  if (base == RangeProblem.order) return ShiftProblem.order;
  if (base == RangeProblem.overlap) return ShiftProblem.overlap;
  final openMin = minutesOf(salon.open);
  final closeMin = closingMinutes(salon.open, salon.close);
  for (final range in ranges) {
    final start = minutesOf(range.start);
    final end = minutesOf(range.end);
    if (start < openMin || end > closeMin) return ShiftProblem.outside;
  }
  return null;
}
