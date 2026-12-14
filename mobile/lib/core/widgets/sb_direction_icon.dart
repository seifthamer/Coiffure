import 'package:flutter/material.dart';

/// Points backward or forward with the icon the current platform uses.
///
/// iOS and macOS use the chevron. Android and the other platforms use the
/// arrow. The glyphs already mirror for RTL.
class SbDirectionIcon extends StatelessWidget {
  const SbDirectionIcon({this.back = false, this.color, this.size, super.key});

  final bool back;
  final Color? color;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final apple = switch (Theme.of(context).platform) {
      TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    };
    final icon = switch ((apple, back)) {
      (true, true) => Icons.arrow_back_ios_new_rounded,
      (true, false) => Icons.arrow_forward_ios_rounded,
      (false, true) => Icons.arrow_back_rounded,
      (false, false) => Icons.arrow_forward_rounded,
    };
    return Icon(icon, color: color, size: size);
  }
}
