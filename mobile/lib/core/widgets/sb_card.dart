import 'package:flutter/material.dart';

import '../motion/haptics.dart';
import '../theme/app_colors.dart';
import '../theme/app_shadow.dart';
import '../theme/app_tokens.dart';
import '../theme/pole_stripe_painter.dart';
import '../theme/razor_cut_shape.dart';

class SbCard extends StatefulWidget {
  const SbCard({
    required this.child,
    this.onTap,
    this.onLongPress,
    this.razorCut = false,
    this.stripe = false,
    this.semanticLabel,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool razorCut;
  final bool stripe;
  final String? semanticLabel;

  @override
  State<SbCard> createState() => _SbCardState();
}

class _SbCardState extends State<SbCard> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final shape = widget.razorCut
        ? const RazorCutShape()
        : RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.card),
            side: BorderSide(color: colors.brass.withValues(alpha: 0.28)),
          );
    final shadows = AppShadow.card(colors, dark: dark);
    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel,
      child: AnimatedScale(
        scale: _pressed && !reduce ? 0.98 : 1,
        duration: reduce ? Duration.zero : AppMotion.fast,
        curve: Curves.easeOutCubic,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: colors.surface,
            shape: shape,
            shadows: shadows,
          ),
          child: Material(
            type: MaterialType.transparency,
            shape: shape,
            child: InkWell(
              customBorder: shape,
              onTap: widget.onTap == null
                  ? null
                  : () {
                      tick();
                      widget.onTap!();
                    },
              onLongPress: widget.onLongPress,
              onHighlightChanged: (value) => setState(() => _pressed = value),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.stripe)
                    SizedBox(
                      height: AppSpace.sm,
                      child: CustomPaint(
                        painter: PoleStripePainter(
                          ink: colors.gold,
                          brass: colors.brass,
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpace.sm),
                    child: widget.child,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
