import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';

class LoginResultMark extends StatelessWidget {
  const LoginResultMark({required this.ok, required this.label, super.key});

  final bool ok;
  final String label;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final color = ok ? context.colors.moss : context.colors.clay;
    return Semantics(
      label: label,
      child: SizedBox(
        width: AppSpace.xxl * 2,
        height: AppSpace.xxl * 2,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: reduce ? 1 : 0, end: 1),
          duration: reduce ? Duration.zero : AppMotion.splash,
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            return CustomPaint(
              painter: _MarkPainter(progress: value, ok: ok, color: color),
            );
          },
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter({
    required this.progress,
    required this.ok,
    required this.color,
  });

  final double progress;
  final bool ok;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * 0.28;
    final glow = (0.25 + 0.75 * progress).clamp(0.0, 1.0);
    canvas.drawCircle(
      center,
      radius * (1.15 + progress * 0.35),
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: 0.28 * glow),
            color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 1.8)),
    );
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = color;
    final sweep = (progress / 0.62).clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep * math.pi * 2,
      false,
      stroke,
    );
    if (progress > 0.45) {
      final t = ((progress - 0.45) / 0.55).clamp(0.0, 1.0);
      final path = ok ? _check(center, radius, t) : _cross(center, radius, t);
      canvas.drawPath(path, stroke);
    }
    if (progress > 0.55) {
      final travel = ((progress - 0.55) / 0.45).clamp(0.0, 1.0);
      final fade = 1 - travel;
      for (var i = 0; i < 12; i++) {
        final angle = (i / 12) * math.pi * 2;
        final distance = radius * (1.05 + travel * 0.7);
        final dot =
            center + Offset(math.cos(angle), math.sin(angle)) * distance;
        canvas.drawCircle(
          dot,
          2.2 * (1 - travel * 0.45),
          Paint()..color = color.withValues(alpha: 0.85 * fade),
        );
      }
    }
  }

  Path _check(Offset center, double radius, double t) {
    final start = center + Offset(-radius * 0.38, radius * 0.02);
    final mid = center + Offset(-radius * 0.08, radius * 0.32);
    final end = center + Offset(radius * 0.42, -radius * 0.34);
    final path = Path()..moveTo(start.dx, start.dy);
    if (t < 0.45) {
      final point = Offset.lerp(start, mid, t / 0.45)!;
      path.lineTo(point.dx, point.dy);
    } else {
      path.lineTo(mid.dx, mid.dy);
      final point = Offset.lerp(mid, end, (t - 0.45) / 0.55)!;
      path.lineTo(point.dx, point.dy);
    }
    return path;
  }

  Path _cross(Offset center, double radius, double t) {
    final span = radius * 0.34;
    final firstStart = center + Offset(-span, -span);
    final firstEnd = center + Offset(span, span);
    final secondStart = center + Offset(span, -span);
    final secondEnd = center + Offset(-span, span);
    final path = Path()..moveTo(firstStart.dx, firstStart.dy);
    if (t < 0.5) {
      final point = Offset.lerp(firstStart, firstEnd, t / 0.5)!;
      path.lineTo(point.dx, point.dy);
      return path;
    }
    path.lineTo(firstEnd.dx, firstEnd.dy);
    path.moveTo(secondStart.dx, secondStart.dy);
    final point = Offset.lerp(secondStart, secondEnd, (t - 0.5) / 0.5)!;
    path.lineTo(point.dx, point.dy);
    return path;
  }

  @override
  bool shouldRepaint(covariant _MarkPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.ok != ok ||
        oldDelegate.color != color;
  }
}
