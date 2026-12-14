import 'package:flutter/material.dart';

import 'app_colors.dart';

class PoleStripePainter extends CustomPainter {
  const PoleStripePainter({
    required this.ink,
    required this.brass,
    this.shift = 0,
  });

  final Color ink;
  final Color brass;
  final double shift;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round;
    final span = size.width + size.height + 48;
    const gap = 28.0;
    var index = 0;
    for (var start = -size.height + shift; start < span; start += gap) {
      paint.color = (index.isEven ? brass : ink).withValues(
        alpha: index.isEven ? 0.22 : 0.1,
      );
      canvas.drawLine(
        Offset(start, 0),
        Offset(start - size.height, size.height),
        paint,
      );
      index += 1;
    }
  }

  @override
  bool shouldRepaint(PoleStripePainter oldDelegate) {
    return oldDelegate.shift != shift ||
        oldDelegate.ink != ink ||
        oldDelegate.brass != brass;
  }
}

class PoleStripeBackdrop extends StatelessWidget {
  const PoleStripeBackdrop({required this.child, this.shift = 0, super.key});

  final Widget child;
  final double shift;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return CustomPaint(
      painter: PoleStripePainter(
        ink: colors.gold,
        brass: colors.brass,
        shift: shift,
      ),
      child: child,
    );
  }
}
