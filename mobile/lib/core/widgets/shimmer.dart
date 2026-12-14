import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

class Shimmer extends StatefulWidget {
  const Shimmer({required this.child, super.key});

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      return ColoredBox(color: colors.mist, child: widget.child);
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final slide = rtl ? 1 - _controller.value : _controller.value;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                colors.mist,
                colors.brass.withValues(alpha: 0.45),
                colors.mist,
              ],
              stops: [
                (slide - 0.3).clamp(0, 1),
                slide.clamp(0, 1),
                (slide + 0.3).clamp(0, 1),
              ],
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    this.height = AppLayout.minTarget,
    this.width,
    this.radius = AppRadius.control,
    super.key,
  });

  final double height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: context.colors.mist,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

class ShimmerLine extends StatelessWidget {
  const ShimmerLine({this.width = 160, super.key});

  final double width;

  @override
  Widget build(BuildContext context) {
    return ShimmerBox(
      height: AppType.body,
      width: width,
      radius: AppRadius.chip,
    );
  }
}

class ShimmerAvatar extends StatelessWidget {
  const ShimmerAvatar({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShimmerBox(
      width: AppLayout.minTarget,
      height: AppLayout.minTarget,
      radius: AppRadius.chip,
    );
  }
}

class ShimmerCard extends StatelessWidget {
  const ShimmerCard({this.height = 96, super.key});

  final double height;

  @override
  Widget build(BuildContext context) {
    return ShimmerBox(height: height, radius: AppRadius.card);
  }
}

class SalonCardSkeleton extends StatelessWidget {
  const SalonCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShimmerCard(height: 148);
  }
}

class ServiceTileSkeleton extends StatelessWidget {
  const ServiceTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShimmerCard(height: 72);
  }
}

class BarberCardSkeleton extends StatelessWidget {
  const BarberCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShimmerCard(height: 88);
  }
}

class TimeChipGridSkeleton extends StatelessWidget {
  const TimeChipGridSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: AppSpace.xs,
      runSpacing: AppSpace.xs,
      children: [
        ShimmerBox(width: 88, height: AppLayout.minTarget),
        ShimmerBox(width: 88, height: AppLayout.minTarget),
        ShimmerBox(width: 88, height: AppLayout.minTarget),
        ShimmerBox(width: 88, height: AppLayout.minTarget),
        ShimmerBox(width: 88, height: AppLayout.minTarget),
        ShimmerBox(width: 88, height: AppLayout.minTarget),
      ],
    );
  }
}

class BookingRowSkeleton extends StatelessWidget {
  const BookingRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShimmerCard(height: 96);
  }
}

class StatCardSkeleton extends StatelessWidget {
  const StatCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShimmerCard(height: AppSpace.xxl * 4);
  }
}

class ChartSkeleton extends StatelessWidget {
  const ChartSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShimmerCard(height: AppSpace.xxl * 5);
  }
}

class SettingsTileSkeleton extends StatelessWidget {
  const SettingsTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShimmerCard(height: 64);
  }
}
