import 'package:flutter/material.dart';

import '../../../core/motion/haptics.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import 'login_style.dart';

class LoginSignInButton extends StatefulWidget {
  const LoginSignInButton({
    required this.label,
    required this.onPressed,
    this.loading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  State<LoginSignInButton> createState() => _LoginSignInButtonState();
}

class _LoginSignInButtonState extends State<LoginSignInButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glow;
  var _pressed = false;
  var _hovered = false;

  @override
  void initState() {
    super.initState();
    _glow = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      _glow.stop();
      _glow.value = 0.45;
      return;
    }
    if (!_glow.isAnimating) _glow.repeat(reverse: true);
  }

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final tappable = widget.onPressed != null && !widget.loading;
    final lit = tappable || widget.loading;
    final end = colors.gold;
    final radius = BorderRadius.circular(AppRadius.control);
    return Semantics(
      button: true,
      label: widget.label,
      enabled: tappable,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedBuilder(
          animation: _glow,
          builder: (context, child) {
            final pulse = reduce ? 0.45 : _glow.value;
            final glow = lit ? (_hovered ? 0.85 : 0.35 + pulse * 0.4) : 0.0;
            return DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(
                    color: colors.brass.withValues(alpha: glow * 0.55),
                    blurRadius: 12 + pulse * 10,
                  ),
                  BoxShadow(
                    color: colors.gold.withValues(alpha: glow * 0.28),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: child,
            );
          },
          child: AnimatedScale(
            scale: _pressed && !reduce ? 0.98 : 1,
            duration: reduce ? Duration.zero : AppMotion.fast,
            curve: Curves.easeOutCubic,
            child: Material(
              color: colors.surface.withValues(alpha: 0),
              borderRadius: radius,
              child: InkWell(
                onTap: tappable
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
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.centerStart,
                      end: AlignmentDirectional.centerEnd,
                      colors: lit
                          ? [colors.brass, end]
                          : [
                              colors.brass.withValues(alpha: 0.35),
                              end.withValues(alpha: 0.35),
                            ],
                    ),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: AppLayout.buttonHeight,
                    child: Center(
                      child: widget.loading
                          ? SizedBox(
                              width: AppType.title,
                              height: AppType.title,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colors.ink,
                              ),
                            )
                          : Text(
                              widget.label,
                              textAlign: TextAlign.center,
                              style: loginText(
                                context,
                                size: AppType.body,
                                weight: FontWeight.w700,
                                color: colors.ink,
                                height: 1.2,
                                tracking: 0.6,
                              ),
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
}
