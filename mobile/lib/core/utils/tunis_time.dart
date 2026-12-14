DateTime tunisNow() => DateTime.now().toUtc().add(const Duration(hours: 1));

DateTime tunisToday() {
  final now = tunisNow();
  return DateTime(now.year, now.month, now.day);
}

String isoDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

List<DateTime> upcomingDays({int count = 14}) {
  final start = tunisToday();
  return List.generate(count, (index) => start.add(Duration(days: index)));
}

enum DayPart { morning, afternoon, evening }

DayPart dayPartOf(String hhmm) {
  final hour = int.tryParse(hhmm.split(':').first) ?? 0;
  if (hour < 12) return DayPart.morning;
  if (hour < 17) return DayPart.afternoon;
  return DayPart.evening;
}

int minutesOf(String hhmm) {
  final parts = hhmm.split(':');
  if (parts.length != 2) return -1;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) return -1;
  return hour * 60 + minute;
}

/// Closing at 00:00 means the end of that working day, not the morning.
int closingMinutes(String open, String close) {
  final start = minutesOf(open);
  final end = minutesOf(close);
  if (close == '00:00' && start > 0) return 24 * 60;
  return end;
}

bool canCancelAt(DateTime startAt, DateTime now) {
  return startAt.toUtc().isAfter(now.toUtc().add(const Duration(hours: 3)));
}

String greetingKey(DateTime tunisClock) {
  if (tunisClock.hour < 12) return 'morning';
  if (tunisClock.hour < 18) return 'afternoon';
  return 'evening';
}
