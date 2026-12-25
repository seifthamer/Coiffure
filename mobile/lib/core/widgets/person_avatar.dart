import 'package:flutter/material.dart';

import '../network/dio_client.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

final _storedAvatar = RegExp(r'^avatars/([a-f0-9]{32}\.jpg)$');

/// Google pictures stay as they are. Photos taken in the app are stored
/// on the API and need the server address in front.
String? resolveAvatarUrl(String? raw) {
  final value = raw?.trim() ?? '';
  if (value.isEmpty) return null;
  if (value.startsWith('http://') || value.startsWith('https://')) return value;
  final match = _storedAvatar.firstMatch(value);
  if (match == null) return null;
  final base = resolveApiBaseUrl();
  if (base == null || base.isEmpty) return null;
  final root = base.endsWith('/') ? base.substring(0, base.length - 1) : base;
  return '$root/api/public/avatars/${match.group(1)}';
}

Map<String, String>? avatarHeaders(String url) {
  if (!url.contains('ngrok')) return null;
  return const {'ngrok-skip-browser-warning': 'true'};
}

class PersonAvatar extends StatelessWidget {
  const PersonAvatar({
    required this.name,
    this.imageUrl,
    this.radius = AppSpace.lg,
    super.key,
  });

  final String name;
  final String? imageUrl;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final initials = Text(
      _initials(name),
      style: Theme.of(
        context,
      ).textTheme.labelLarge?.copyWith(color: colors.ink),
    );
    final resolved = resolveAvatarUrl(imageUrl);
    return CircleAvatar(
      radius: radius,
      backgroundColor: colors.brass,
      child: resolved == null
          ? initials
          : ClipOval(
              child: Image.network(
                resolved,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                headers: avatarHeaders(resolved),
                errorBuilder: (_, _, _) => initials,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return initials;
                },
              ),
            ),
    );
  }
}

String _initials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  String first(String value) {
    final iterator = value.runes.iterator;
    if (!iterator.moveNext()) return '';
    return String.fromCharCode(iterator.current).toUpperCase();
  }

  if (parts.length == 1) return first(parts.first);
  return '${first(parts.first)}${first(parts.last)}';
}
