import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../catalog/salon_services.dart';
import '../network/dio_client.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

final _uploadPhoto = RegExp(r'^uploads/([a-f0-9]{32}\.jpg)$');

String? serviceUploadPhotoUrl(String image) {
  final match = _uploadPhoto.firstMatch(image.trim());
  if (match == null) return null;
  final base = resolveApiBaseUrl();
  if (base == null || base.isEmpty) return null;
  final root = base.endsWith('/') ? base.substring(0, base.length - 1) : base;
  return '$root/api/public/services/photos/${match.group(1)}';
}

class ServiceThumb extends StatelessWidget {
  const ServiceThumb({
    required this.image,
    required this.category,
    this.size = 64,
    this.width,
    this.bytes,
    this.radius = AppRadius.control,
    super.key,
  });

  final String image;
  final String category;
  final double size;
  final double? width;
  final Uint8List? bytes;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: width ?? size,
        height: size,
        child: _photo(colors.mist),
      ),
    );
  }

  Widget _photo(Color fallback) {
    final shot = bytes;
    if (shot != null && shot.isNotEmpty) {
      return Image.memory(
        shot,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => ColoredBox(color: fallback),
      );
    }
    final remote = serviceUploadPhotoUrl(image);
    if (remote != null) {
      return Image.network(
        remote,
        fit: BoxFit.cover,
        headers: remote.contains('ngrok')
            ? const {'ngrok-skip-browser-warning': 'true'}
            : null,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => ColoredBox(color: fallback),
      );
    }
    return Image.asset(
      salonServiceImage(image: image, category: category),
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => ColoredBox(color: fallback),
    );
  }
}
