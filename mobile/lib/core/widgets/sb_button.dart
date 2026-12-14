import 'package:flutter/material.dart';

import '../motion/haptics.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

enum SbButtonVariant { primary, secondary, ghost }

class SbButton extends StatefulWidget {
  const SbButton({
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.variant = SbButtonVariant.primary,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final SbButtonVariant variant;

  @override
  State<SbButton> createState() => _SbButtonState();
}

class _SbButtonState extends State<SbButton> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final enabled = widget.onPressed != null && !widget.loading;
    final foreground = switch (widget.variant) {
      SbButtonVariant.primary => colors.ink,
      SbButtonVariant.secondary => colors.brass,
      SbButtonVariant.ghost => colors.brass,
    };
    final radius = BorderRadius.circular(AppRadius.control);
    final roseToGold = [colors.brass, colors.gold];
    return Semantics(
      button: true,
      label: widget.label,
      enabled: enabled,
      child: AnimatedScale(
        scale: _pressed && !reduce ? 0.98 : 1,
        duration: reduce ? Duration.zero : AppMotion.fast,
        curve: Curves.easeOutCubic,
        child: Material(
          color: widget.variant == SbButtonVariant.primary
              ? colors.surface.withValues(alpha: 0)
              : (enabled ? _fill(colors) : colors.mist),
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: enabled ? _border(colors) : colors.mist),
          ),
          child: InkWell(
            onTap: enabled
                ? () {
                    buzz();
                    widget.onPressed!();
                  }
                : null,
            onHighlightChanged: (value) => setState(() => _pressed = value),
            borderRadius: radius,
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: widget.variant == SbButtonVariant.primary && enabled
                    ? LinearGradient(
                        begin: AlignmentDirectional.centerStart,
                        end: AlignmentDirectional.centerEnd,
                        colors: roseToGold,
                      )
                    : null,
                color: widget.variant == SbButtonVariant.primary
                    ? null
                    : (enabled ? _fill(colors) : colors.mist),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppLayout.buttonHeight,
                  minWidth: AppLayout.minTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
                  child: Center(
                    child: widget.loading
                        ? SizedBox(
                            width: AppType.body,
                            height: AppType.body,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: foreground,
                            ),
                          )
                        : Text(
                            widget.label,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: enabled ? foreground : colors.text,
                                ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _fill(AppColors colors) {
    return switch (widget.variant) {
      SbButtonVariant.primary => colors.brass,
      SbButtonVariant.secondary => colors.surface,
      SbButtonVariant.ghost => colors.surface.withValues(alpha: 0),
    };
  }

  Color _border(AppColors colors) {
    return switch (widget.variant) {
      SbButtonVariant.primary => colors.brass,
      SbButtonVariant.secondary => colors.mist,
      SbButtonVariant.ghost => colors.surface.withValues(alpha: 0),
    };
  }
}
