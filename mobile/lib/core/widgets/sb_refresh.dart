import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../motion/haptics.dart';
import '../theme/app_colors.dart';
import '../theme/app_shadow.dart';
import '../theme/app_tokens.dart';

/// Lets a short list still overscroll so [SbRefresh] can arm.
const ScrollPhysics sbRefreshPhysics = AlwaysScrollableScrollPhysics();

/// Awaits a provider reload without keeping the loaded value.
Future<void> holdRefresh(Future<Object?> future) {
  return future.then((_) {});
}

/// Pull-to-refresh that lowers a brass barber pole instead of the default spinner.
class SbRefresh extends StatefulWidget {
  const SbRefresh({required this.onRefresh, required this.child, super.key});

  final RefreshCallback onRefresh;
  final Widget child;

  @override
  State<SbRefresh> createState() => _SbRefreshState();
}

class _SbRefreshState extends State<SbRefresh>
    with SingleTickerProviderStateMixin {
  static const _travel = 72.0;

  RefreshIndicatorStatus? _status;
  double _drag = 0;
  var _armedHaptic = false;

  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  bool get _refreshing =>
      _status == RefreshIndicatorStatus.refresh ||
      _status == RefreshIndicatorStatus.snap;

  bool get _holding => _refreshing || _status == RefreshIndicatorStatus.done;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncSpin();
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  void _syncSpin() {
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce || !_refreshing) {
      _spin.stop();
      return;
    }
    if (!_spin.isAnimating) _spin.repeat();
  }

  void _onStatus(RefreshIndicatorStatus? status) {
    if (status == RefreshIndicatorStatus.armed && !_armedHaptic) {
      _armedHaptic = true;
      tick();
    }
    if (status == RefreshIndicatorStatus.canceled ||
        status == RefreshIndicatorStatus.done ||
        status == null) {
      _armedHaptic = false;
    }
    setState(() {
      _status = status;
      if (status == RefreshIndicatorStatus.canceled ||
          status == RefreshIndicatorStatus.done ||
          status == null) {
        _drag = 0;
      }
    });
    _syncSpin();
  }

  /// Android clamps the list, so the pull distance arrives as overscroll.
  /// iOS moves [ScrollMetrics.pixels] past the edge, which we read directly.
  bool _track(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
      return false;
    }
    if (_holding) return false;
    final min = notification.metrics.minScrollExtent;
    final pixels = notification.metrics.pixels;
    if (pixels < min) {
      _setDrag((min - pixels) / _travel);
      return false;
    }
    if (notification is! OverscrollNotification || pixels > min + 1) {
      return false;
    }
    _setDrag((_drag * _travel - notification.overscroll) / _travel);
    return false;
  }

  void _setDrag(double raw) {
    final next = raw.clamp(0.0, 1.35);
    if ((next - _drag).abs() < 0.012) return;
    setState(() => _drag = next);
  }

  Future<void> _refresh() async {
    final started = DateTime.now();
    try {
      await widget.onRefresh();
    } finally {
      if (mounted && !MediaQuery.disableAnimationsOf(context)) {
        final left =
            AppMotion.normal +
            AppMotion.fast -
            DateTime.now().difference(started);
        if (left > Duration.zero) await Future<void>.delayed(left);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final progress = _refreshing ? 1.0 : _drag.clamp(0.0, 1.0);
    final show = progress > 0.04 || _refreshing;
    final turn = _refreshing ? _spin.value : _drag;
    return RefreshIndicator.noSpinner(
      onRefresh: _refresh,
      onStatusChange: _onStatus,
      semanticsLabel: l10n.pullToRefresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: _track,
        child: Stack(
          fit: StackFit.passthrough,
          clipBehavior: Clip.none,
          children: [
            widget.child,
            PositionedDirectional(
              top: AppSpace.xs,
              start: 0,
              end: 0,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  excluding: !show,
                  child: Semantics(
                    label: l10n.pullToRefresh,
                    liveRegion: _refreshing,
                    child: Center(
                      child: AnimatedBuilder(
                        animation: _spin,
                        builder: (context, _) => _HungPole(
                          progress: progress,
                          turn: _refreshing ? _spin.value : turn,
                          armed:
                              _status == RefreshIndicatorStatus.armed ||
                              _refreshing,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-height empty or error body that can still be pulled.
class SbRefreshBox extends StatelessWidget {
  const SbRefreshBox({required this.onRefresh, required this.child, super.key});

  final RefreshCallback onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SbRefresh(
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final height = constraints.maxHeight;
          return ListView(
            physics: sbRefreshPhysics,
            children: [
              SizedBox(
                height: height.isFinite ? height : null,
                child: Center(child: child),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HungPole extends StatelessWidget {
  const _HungPole({
    required this.progress,
    required this.turn,
    required this.armed,
  });

  final double progress;
  final double turn;
  final bool armed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final shown = progress.clamp(0.0, 1.0);
    return Opacity(
      opacity: shown,
      child: Transform.translate(
        offset: Offset(0, -16 * (1 - shown)),
        child: Transform.scale(
          scale: 0.8 + 0.2 * shown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 2, height: 12, color: colors.brass),
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                  border: Border.all(
                    color: armed ? colors.brass : colors.muted,
                    width: 2,
                  ),
                  boxShadow: AppShadow.card(colors, dark: dark),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                  child: SizedBox(
                    width: 26,
                    height: 52,
                    child: CustomPaint(
                      painter: _HelixPainter(
                        ink: colors.text,
                        bone: colors.surface,
                        brass: colors.brass,
                        shift: turn,
                      ),
                      child: const Column(
                        children: [_PoleCap(), Spacer(), _PoleCap()],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PoleCap extends StatelessWidget {
  const _PoleCap();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.brass,
      child: const SizedBox(height: 7, width: double.infinity),
    );
  }
}

class _HelixPainter extends CustomPainter {
  const _HelixPainter({
    required this.ink,
    required this.bone,
    required this.brass,
    required this.shift,
  });

  final Color ink;
  final Color bone;
  final Color brass;
  final double shift;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    const band = 9.0;
    final cycle = band * 3;
    final dx = (shift % 1) * cycle;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    var index = 0;
    for (
      var x = -size.height - cycle + dx;
      x < size.width + size.height;
      x += band
    ) {
      paint.color = switch (index % 3) {
        0 => brass,
        1 => bone,
        _ => ink,
      };
      canvas.drawPath(
        Path()
          ..moveTo(x, 0)
          ..lineTo(x + band, 0)
          ..lineTo(x + band - size.height, size.height)
          ..lineTo(x - size.height, size.height)
          ..close(),
        paint,
      );
      index += 1;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HelixPainter oldDelegate) {
    return oldDelegate.shift != shift ||
        oldDelegate.ink != ink ||
        oldDelegate.bone != bone ||
        oldDelegate.brass != brass;
  }
}
