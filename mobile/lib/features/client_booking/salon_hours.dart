import '../../core/models/salon.dart';
import '../../core/utils/tunis_time.dart';

bool isOpenAt(Salon salon, DateTime tunisClock) {
  final day = tunisClock.weekday % 7;
  final matches = salon.openingHours.where((hour) => hour.day == day);
  if (matches.isEmpty) return false;
  final hour = matches.first;
  if (hour.closed) return false;
  final nowMin = tunisClock.hour * 60 + tunisClock.minute;
  final open = minutesOf(hour.open);
  final close = closingMinutes(hour.open, hour.close);
  if (open < 0 || close < 0) return false;
  return nowMin >= open && nowMin < close;
}

bool isOpenNow(Salon salon) => isOpenAt(salon, tunisNow());

OpeningHour? hoursToday(Salon salon) => hoursOn(salon, tunisNow());

/// Monday through Sunday. Sunday is 0, matching [DateTime.weekday] % 7.
const weekDayOrder = [1, 2, 3, 4, 5, 6, 0];

/// Monday through Sunday. Consecutive days with the same hours form one row.
List<HoursGroup> groupOpeningHours(List<OpeningHour> hours) {
  const order = weekDayOrder;
  final byDay = {for (final hour in hours) hour.day: hour};
  final groups = <HoursGroup>[];
  for (final day in order) {
    final hour = byDay[day];
    if (hour == null) continue;
    final last = groups.isEmpty ? null : groups.last;
    final previous = last?.days.last;
    if (last != null &&
        previous != null &&
        order.indexOf(day) == order.indexOf(previous) + 1 &&
        _sameSchedule(last.hour, hour)) {
      groups[groups.length - 1] = HoursGroup(
        days: [...last.days, day],
        hour: hour,
      );
    } else {
      groups.add(HoursGroup(days: [day], hour: hour));
    }
  }
  return groups;
}

bool _sameSchedule(OpeningHour left, OpeningHour right) {
  if (left.closed || right.closed) return left.closed && right.closed;
  return left.open == right.open && left.close == right.close;
}

class HoursGroup {
  const HoursGroup({required this.days, required this.hour});

  final List<int> days;
  final OpeningHour hour;

  bool includes(int day) => days.contains(day);
}

OpeningHour? hoursOn(Salon salon, DateTime date) {
  final day = date.weekday % 7;
  final matches = salon.openingHours.where((hour) => hour.day == day);
  if (matches.isEmpty) return null;
  return matches.first;
}
