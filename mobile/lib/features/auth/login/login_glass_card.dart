import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';

class LoginGlassCard extends StatelessWidget {
  const LoginGlassCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final radius = BorderRadius.circular(AppRadius.sheet);
    final panel = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        color: colors.surface.withValues(alpha: 0.82),
        border: Border.all(color: colors.mist),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.center,
                  colors: [
                    colors.text.withValues(alpha: 0.06),
                    colors.text.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpace.md,
              AppSpace.lg,
              AppSpace.md,
              AppSpace.md,
            ),
            child: child,
          ),
        ],
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: colors.brass.withValues(alpha: 0.22),
            blurRadius: 32,
            offset: const Offset(0, 16),
          ),
          BoxShadow(color: colors.ink.withValues(alpha: 0.08), blurRadius: 22),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: reduce
            ? panel
            : BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: panel,
              ),
      ),
    );
  }
}
