final _phone = RegExp(r'^(?:\+216)?(\d{8})$');

String? canonicalPhone(String input) {
  final compact = input.replaceAll(RegExp(r'[\s-]'), '');
  final match = _phone.firstMatch(compact);
  if (match == null) return null;
  return '+216${match.group(1)}';
}

bool validClientName(String input) => input.trim().length >= 2;
