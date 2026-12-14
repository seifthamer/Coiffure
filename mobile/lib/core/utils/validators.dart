import 'package:flutter/foundation.dart';

import '../l10n/generated/app_localizations.dart';

String? emailError(String value, AppLocalizations l10n) {
  final text = value.trim();
  if (text.isEmpty) return l10n.fieldRequired;
  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text);
  if (!ok) return l10n.invalidEmail;
  return null;
}

String? passwordError(String value, AppLocalizations l10n) {
  if (value.isEmpty) return l10n.fieldRequired;
  if (value.length < 8 || value.length > 72) return l10n.passwordTooShort;
  return null;
}

String? confirmPasswordError(
  String password,
  String confirm,
  AppLocalizations l10n,
) {
  if (confirm.isEmpty) return l10n.fieldRequired;
  if (password != confirm) return l10n.passwordMismatch;
  return null;
}

String? nameError(String value, AppLocalizations l10n) {
  final text = value.trim();
  if (text.length < 2) return l10n.fieldRequired;
  return null;
}

bool validMapLink(String value) {
  final uri = Uri.tryParse(value.trim());
  if (uri == null || (!uri.isScheme('https') && !uri.isScheme('http'))) {
    return false;
  }
  if (uri.host.isEmpty) return false;
  final host = uri.host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');
  final path = uri.path.toLowerCase();
  if (host == 'maps.apple.com') return true;
  if (host == 'maps.google.com' || host == 'maps.app.goo.gl') return true;
  if (host == 'google.com' || host.endsWith('.google.com')) {
    return path.contains('/maps');
  }
  if (host == 'goo.gl') return path.contains('maps');
  return false;
}

String? mapLinkFromText(String raw) {
  final match = RegExp(
    r'https?://[^\s<>]+',
    caseSensitive: false,
  ).firstMatch(raw);
  if (match == null) return null;
  var url = match.group(0)!;
  while (url.endsWith('.') ||
      url.endsWith(',') ||
      url.endsWith(')') ||
      url.endsWith(']')) {
    url = url.substring(0, url.length - 1);
  }
  return validMapLink(url) ? url : null;
}

Uri externalMapUri(String address) {
  final query = address.trim();
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    return Uri.https('maps.apple.com', '/', {
      if (query.isNotEmpty) 'q': query,
    });
  }
  if (query.isEmpty) return Uri.parse('https://maps.google.com/');
  return Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': query,
  });
}

String? phoneError(String value, AppLocalizations l10n) {
  final text = value.replaceAll(RegExp(r'\s'), '');
  if (text.isEmpty) return l10n.fieldRequired;
  if (!RegExp(r'^(\+216)?\d{8}$').hasMatch(text)) return l10n.invalidPhone;
  return null;
}

String canonicalPhone(String value) {
  final text = value.replaceAll(RegExp(r'\s'), '');
  if (text.startsWith('+216')) return text;
  return '+216$text';
}
