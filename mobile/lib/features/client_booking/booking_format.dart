import 'package:intl/intl.dart';

import '../../core/l10n/generated/app_localizations.dart';

String formatIsoDate(String iso, String languageCode) {
  final parts = iso.split('-');
  if (parts.length != 3) return iso;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null) return iso;
  return DateFormat.yMMMEd(languageCode).format(DateTime(year, month, day));
}

String formatWeekday(DateTime date, String languageCode) {
  return DateFormat.E(languageCode).format(date);
}

String formatMonthDay(DateTime date, String languageCode) {
  return DateFormat.MMMd(languageCode).format(date);
}

String statusLabel(AppLocalizations l10n, String status) {
  return switch (status) {
    'confirmed' => l10n.statusConfirmed,
    'cancelled' => l10n.statusCancelled,
    'completed' => l10n.statusCompleted,
    'no_show' => l10n.statusNoShow,
    _ => status,
  };
}
