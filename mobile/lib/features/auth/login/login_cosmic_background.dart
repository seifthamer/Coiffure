import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class LoginCosmicBackground extends StatefulWidget {
  const LoginCosmicBackground({super.key});

  @override
  State<LoginCosmicBackground> createState() => _LoginCosmicBackgroundState();
}

class _LoginCosmicBackgroundState extends State<LoginCosmicBackground>
    with TickerProviderStateMixin {
  late final AnimationController _spin;
  late final AnimationController _twinkle;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 36),
    );
    _twinkle = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      _spin.stop();
      _twinkle.stop();
      _spin.value = 0.18;
      _twinkle.value = 0.55;
      return;
    }
    if (!_spin.isAnimating) _spin.repeat();
    if (!_twinkle.isAnimating) _twinkle.repeat();
  }

  @override
  void dispose() {
    _spin.dispose();
    _twinkle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge([_spin, _twinkle]),
        builder: (context, _) {
          return CustomPaint(
            painter: _CosmicPainter(
              spin: _spin.value,
              twinkle: _twinkle.value,
              colors: context.colors,
            ),
            child: const SizedBox.expand(),
          );
        },
      ),
    );
  }
}

class _Star {
  const _Star(this.x, this.y, this.radius, this.phase);

  final double x;
  final double y;
  final double radius;
  final double phase;
}

final List<_Star> _stars = _buildStars();

List<_Star> _buildStars() {
  final random = math.Random(7);
  return List.generate(46, (_) {
    return _Star(
      random.nextDouble(),
      random.nextDouble(),
      0.6 + random.nextDouble() * 1.5,
      random.nextDouble(),
    );
  });
}

class _CosmicPainter extends CustomPainter {
  const _CosmicPainter({
    required this.spin,
    required this.twinkle,
    required this.colors,
  });

  final double spin;
  final double twinkle;
  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.drawRect(Offset.zero & size, Paint()..color = colors.bone);
    final drift = Offset(
      math.sin(spin * math.pi * 2) * 18,
      math.cos(spin * math.pi * 2) * 12,
    );
    _nebula(
      canvas,
      Offset(size.width * 0.78, size.height * 0.18) + drift,
      size.shortestSide * 0.55,
      colors.brass.withValues(alpha: 0.28),
    );
    _nebula(
      canvas,
      Offset(size.width * 0.16, size.height * 0.72) - drift,
      size.shortestSide * 0.48,
      colors.gold.withValues(alpha: 0.22),
    );
    _nebula(
      canvas,
      Offset(size.width * 0.55, size.height * 0.42) + drift * 0.4,
      size.shortestSide * 0.28,
      colors.mist.withValues(alpha: 0.55),
    );
    for (final star in _stars) {
      final wave = 0.5 + 0.5 * math.sin((twinkle + star.phase) * math.pi * 2);
      final alpha = 0.16 + 0.5 * wave;
      final center = Offset(star.x * size.width, star.y * size.height);
      canvas.drawCircle(
        center,
        star.radius * 2.6,
        Paint()..color = colors.gold.withValues(alpha: alpha * 0.22),
      );
      canvas.drawCircle(
        center,
        star.radius,
        Paint()..color = colors.gold.withValues(alpha: alpha * 0.85),
      );
    }
    final hub = Offset(size.width / 2, size.height * 0.4);
    final reach = size.shortestSide * 0.46;
    _ring(canvas, hub, reach, 0.72, spin, colors.brass);
    _ring(canvas, hub, reach * 0.72, 0.8, -spin * 0.72, colors.gold);
    _ring(canvas, hub, reach * 0.46, 0.66, spin * 1.35, colors.brass);
  }

  void _nebula(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  void _ring(
    Canvas canvas,
    Offset center,
    double radius,
    double squash,
    double turns,
    Color color,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(turns * math.pi * 2);
    canvas.scale(1, squash);
    final rect = Rect.fromCircle(center: Offset.zero, radius: radius);
    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = color.withValues(alpha: 0.16),
    );
    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..shader = SweepGradient(
          colors: [
            color.withValues(alpha: 0),
            color.withValues(alpha: 0.2),
            color,
            color.withValues(alpha: 0.25),
            color.withValues(alpha: 0),
          ],
          stops: const [0, 0.22, 0.5, 0.74, 1],
        ).createShader(rect),
    );
    canvas.drawCircle(Offset(radius, 0), 3.2, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CosmicPainter oldDelegate) {
    return oldDelegate.spin != spin ||
        oldDelegate.twinkle != twinkle ||
        oldDelegate.colors.brass != colors.brass ||
        oldDelegate.colors.gold != colors.gold ||
        oldDelegate.colors.bone != colors.bone;
  }
}
