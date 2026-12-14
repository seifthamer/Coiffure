import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

class FadeSwap extends StatelessWidget {
  const FadeSwap({required this.token, required this.child, super.key});

  final Object token;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: reduce ? Duration.zero : AppMotion.fast,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeOutCubic,
      child: KeyedSubtree(key: ValueKey(token), child: child),
    );
  }
}

class StaggeredEntrance extends StatelessWidget {
  const StaggeredEntrance({
    required this.index,
    required this.child,
    super.key,
  });

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce || index >= 8) return child;
    final start = (index * 0.08).clamp(0.0, 0.7);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 250 + index * 30),
      curve: Interval(start, 1, curve: Curves.easeOutCubic),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * AppMotion.slide),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
