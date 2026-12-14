import 'package:flutter/material.dart';

import 'app_tokens.dart';

class RazorCutShape extends ShapeBorder {
  const RazorCutShape({
    this.radius = AppRadius.card,
    this.cut = AppRadius.razorCut,
  });

  final double radius;
  final double cut;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return getOuterPath(rect, textDirection: textDirection);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final rtl = textDirection == TextDirection.rtl;
    final r = radius.clamp(0.0, rect.shortestSide / 4);
    final c = cut.clamp(r, rect.shortestSide / 2);
    final path = Path();
    if (!rtl) {
      path.moveTo(rect.left + r, rect.top);
      path.lineTo(rect.right - c, rect.top);
      path.lineTo(rect.right, rect.top + c);
      path.lineTo(rect.right, rect.bottom - r);
      path.arcToPoint(
        Offset(rect.right - r, rect.bottom),
        radius: Radius.circular(r),
        clockwise: true,
      );
      path.lineTo(rect.left + r, rect.bottom);
      path.arcToPoint(
        Offset(rect.left, rect.bottom - r),
        radius: Radius.circular(r),
        clockwise: true,
      );
      path.lineTo(rect.left, rect.top + r);
      path.arcToPoint(
        Offset(rect.left + r, rect.top),
        radius: Radius.circular(r),
        clockwise: true,
      );
    } else {
      path.moveTo(rect.left + c, rect.top);
      path.lineTo(rect.right - r, rect.top);
      path.arcToPoint(
        Offset(rect.right, rect.top + r),
        radius: Radius.circular(r),
        clockwise: true,
      );
      path.lineTo(rect.right, rect.bottom - r);
      path.arcToPoint(
        Offset(rect.right - r, rect.bottom),
        radius: Radius.circular(r),
        clockwise: true,
      );
      path.lineTo(rect.left + r, rect.bottom);
      path.arcToPoint(
        Offset(rect.left, rect.bottom - r),
        radius: Radius.circular(r),
        clockwise: true,
      );
      path.lineTo(rect.left, rect.top + c);
    }
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) =>
      RazorCutShape(radius: radius * t, cut: cut * t);
}
