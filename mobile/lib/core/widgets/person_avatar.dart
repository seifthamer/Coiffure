import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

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
    final image = imageUrl?.trim() ?? '';
    return CircleAvatar(
      radius: radius,
      backgroundColor: colors.brass,
      foregroundImage: image.isEmpty ? null : NetworkImage(image),
      child: Text(
        _initials(name),
        style: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(color: colors.ink),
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
