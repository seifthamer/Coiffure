import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/motion/haptics.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/sb_refresh.dart';
import '../../core/widgets/navigation_chrome.dart';
import '../../core/utils/tunis_time.dart';
import '../../core/widgets/sb_direction_icon.dart';
import '../../core/widgets/shimmer.dart';
import '../employee/employee_repository.dart';
import '../employee/employee_shell.dart';
import '../staff/booking_card.dart';
import '../staff/staff_actions.dart';
import 'admin_repository.dart';
import 'admin_tab.dart';
import 'barbers_section.dart';
import 'clients_section.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final stats = ref.watch(dashboardProvider);
    return Scaffold(
      appBar: StaffAppBar(title: l10n.navDashboard),
      body: StaffPage(
        child: Stack(
          children: [
            const Positioned.fill(child: _BrassWash()),
            stats.when(
              loading: () => const Padding(
                padding: EdgeInsetsDirectional.all(AppSpace.sm),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: StatCardSkeleton()),
                        SizedBox(width: AppSpace.sm),
                        Expanded(child: StatCardSkeleton()),
                      ],
                    ),
                    SizedBox(height: AppSpace.sm),
                    StatCardSkeleton(),
                    SizedBox(height: AppSpace.sm),
                    ChartSkeleton(),
                  ],
                ),
              ),
              error: (error, _) => SbRefreshBox(
                onRefresh: () async {
                  await holdRefresh(ref.refresh(dashboardProvider.future));
                },
                child: ErrorView(
                  message: apiErrorText(l10n, error),
                  onRetry: () => ref.invalidate(dashboardProvider),
                ),
              ),
              data: (data) {
                final today = isoDate(tunisToday());
                final orders = BookingsQuery(from: today, to: today);
                return SbRefresh(
                  onRefresh: () async {
                    final stats = ref.refresh(dashboardProvider.future);
                    final list = ref.refresh(
                      adminBookingsProvider(orders).future,
                    );
                    final barbers = ref.refresh(teamProvider('active').future);
                    final pending = ref.refresh(teamProvider('pending').future);
                    final clients = ref.refresh(clientsProvider.future);
                    await stats;
                    await list;
                    await barbers;
                    await pending;
                    await clients;
                  },
                  child: ListView(
                    physics: sbRefreshPhysics,
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpace.sm,
                      AppSpace.sm,
                      AppSpace.sm,
                      AppSpace.lg,
                    ),
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _Metric(
                              icon: Icons.calendar_month_rounded,
                              label: l10n.dashboardToday,
                              value: '${data.todayCount}',
                              motif: const _ChairMotif(),
                            ),
                          ),
                          const SizedBox(width: AppSpace.sm),
                          Expanded(
                            child: _Metric(
                              icon: Icons.account_balance_wallet_rounded,
                              label: l10n.dashboardRevenue,
                              value: money(l10n, data.todayRevenue),
                              motif: const _CoinsMotif(),
                              onTap: () {
                                tick();
                                context.push('/admin/wallet');
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.sm),
                      const _ClientTotalMetric(),
                      const SizedBox(height: AppSpace.lg),
                      const BarbersSection(),
                      const SizedBox(height: AppSpace.lg),
                      const ClientsSection(),
                      const SizedBox(height: AppSpace.lg),
                      _TodayOrders(),
                      const SizedBox(height: AppSpace.lg),
                      _LuxCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const _GoldBadge(
                                  icon: Icons.show_chart_rounded,
                                  compact: true,
                                ),
                                const SizedBox(width: AppSpace.sm),
                                Expanded(
                                  child: Text(
                                    l10n.chartTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleLarge,
                                  ),
                                ),
                                const SizedBox(width: AppSpace.xs),
                                _RangeChip(l10n.chartRange),
                              ],
                            ),
                            const SizedBox(height: AppSpace.sm),
                            if (data.days.isEmpty)
                              EmptyState(
                                title: l10n.chartEmpty,
                                body: l10n.noBookingsBody,
                                icon: Icons.show_chart_rounded,
                              )
                            else
                              SizedBox(
                                height: AppSpace.xxl * 4,
                                child: _WeekChart(days: data.days),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpace.lg),
                      if (data.locations.isEmpty)
                        EmptyState(
                          title: l10n.noSalons,
                          body: l10n.noSalonsBody,
                        )
                      else ...[
                        _Heading(l10n.salonsAdmin),
                        for (var i = 0; i < data.locations.length; i += 1) ...[
                          _SalonRow(
                            salon: data.locations[i],
                            onTap: () {
                              tick();
                              ref.read(adminTabProvider.notifier).state = 1;
                            },
                          ),
                          if (i != data.locations.length - 1)
                            const SizedBox(height: AppSpace.sm),
                        ],
                      ],
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ClientTotalMetric extends ConsumerWidget {
  const _ClientTotalMetric();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final clients = ref.watch(clientsProvider);
    return clients.when(
      loading: () => const StatCardSkeleton(),
      error: (error, _) => ErrorView(
        message: apiErrorText(l10n, error),
        onRetry: () => ref.invalidate(clientsProvider),
      ),
      data: (items) => SizedBox(
        width: double.infinity,
        child: _Metric(
          icon: Icons.people_alt_rounded,
          label: l10n.clientsTitle,
          value: '${items.length}',
          motif: const _PeopleMotif(),
          onTap: () {
            tick();
            context.push('/admin/clients');
          },
        ),
      ),
    );
  }
}

class _TodayOrders extends ConsumerWidget {
  const _TodayOrders();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = isoDate(tunisToday());
    final query = BookingsQuery(from: today, to: today);
    final orders = ref.watch(adminBookingsProvider(query));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.ordersToday,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            TextButton(
              onPressed: () {
                tick();
                ref.read(adminTabProvider.notifier).state = 1;
              },
              child: Text(l10n.seeAllOrders),
            ),
          ],
        ),
        orders.when(
          loading: () => const BookingRowSkeleton(),
          error: (error, _) => ErrorView(
            message: apiErrorText(l10n, error),
            onRetry: () => ref.invalidate(adminBookingsProvider(query)),
          ),
          data: (items) {
            if (items.isEmpty) {
              return EmptyState(
                title: l10n.noBookingsTitle,
                body: l10n.noBookingsBody,
              );
            }
            return Column(
              children: [
                for (final booking in items) ...[
                  BookingCard(
                    booking: booking,
                    onTap: () => context.push('/admin/order', extra: booking),
                  ),
                  const SizedBox(height: AppSpace.sm),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

double _chartMax(List<DayStat> days) {
  var peak = 0;
  for (final day in days) {
    if (day.count > peak) peak = day.count;
  }
  if (peak < 2) return 2;
  return peak + peak * 0.25;
}

double _yInterval(double maxY) => maxY <= 6 ? 1 : (maxY / 4).ceilToDouble();

String _dayNum(String date) {
  if (date.length >= 10) return date.substring(8, 10);
  return date;
}

class _BrassWash extends StatelessWidget {
  const _BrassWash();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(rtl ? -0.8 : 0.8, -0.95),
            radius: 0.85,
            colors: [
              colors.brass.withValues(alpha: dark ? 0.22 : 0.12),
              colors.brass.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}

class _LuxCard extends StatelessWidget {
  const _LuxCard({
    required this.child,
    this.onTap,
    this.semanticLabel,
    this.padding,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(AppRadius.sheet);
    final border = Border.all(
      color: colors.brass.withValues(alpha: dark ? 0.55 : 0.38),
    );
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: colors.brass.withValues(alpha: dark ? 0.22 : 0.1),
              blurRadius: AppSpace.md,
            ),
          ],
        ),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(borderRadius: radius, border: border),
          child: ClipRRect(
            borderRadius: radius,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.alphaBlend(
                      colors.brass.withValues(alpha: dark ? 0.2 : 0.1),
                      colors.surface,
                    ),
                    colors.surface,
                  ],
                ),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onTap,
                  child: Padding(
                    padding:
                        padding ?? const EdgeInsetsDirectional.all(AppSpace.sm),
                    child: child,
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

class _Metric extends StatelessWidget {
  const _Metric({
    required this.icon,
    required this.label,
    required this.value,
    required this.motif,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Widget motif;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final number = int.tryParse(value);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final style = Theme.of(context).textTheme.headlineMedium;
    return _LuxCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      semanticLabel: onTap == null ? null : label,
      child: SizedBox(
        height: AppSpace.xxl * 4,
        child: Stack(
          children: [
            PositionedDirectional(
              end: 0,
              top: 0,
              bottom: 0,
              width: AppSpace.xxl + AppSpace.lg,
              child: motif,
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpace.sm,
                AppSpace.sm,
                AppSpace.lg,
                AppSpace.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _GoldBadge(icon: icon),
                  const Spacer(),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpace.xs),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: number == null || reduce
                        ? Text(value, style: style)
                        : TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: number.toDouble()),
                            duration: AppMotion.normal,
                            curve: Curves.easeOutCubic,
                            builder: (context, current, _) {
                              return Text('${current.round()}', style: style);
                            },
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SalonRow extends StatelessWidget {
  const _SalonRow({required this.salon, required this.onTap});

  final SalonStat salon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return _LuxCard(
      onTap: onTap,
      semanticLabel: '${salon.name}, ${l10n.salonBookings(salon.bookings)}',
      child: Row(
        children: [
          const _GoldBadge(icon: Icons.storefront_rounded),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  salon.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (salon.city.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.xs / 2),
                  Text(
                    salon.city,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${salon.bookings}',
                style: Theme.of(
                  context,
                ).textTheme.headlineMedium?.copyWith(color: colors.brass),
              ),
              Text(
                money(l10n, salon.revenue),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(width: AppSpace.xs),
          SbDirectionIcon(color: colors.brass),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpace.xs,
        bottom: AppSpace.sm,
      ),
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class _GoldBadge extends StatelessWidget {
  const _GoldBadge({required this.icon, this.compact = false});

  final IconData icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final side = compact ? AppSpace.lg + AppSpace.xs : AppLayout.minTarget;
    return Container(
      width: side,
      height: side,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: AppPalette.goldGradient,
        borderRadius: BorderRadius.circular(AppRadius.control),
        boxShadow: [
          BoxShadow(
            color: colors.brass.withValues(alpha: 0.4),
            blurRadius: AppSpace.sm,
          ),
        ],
      ),
      child: Icon(
        icon,
        color: colors.ink,
        size: compact ? AppType.body : AppType.title,
      ),
    );
  }
}

class _RangeChip extends StatelessWidget {
  const _RangeChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.brass.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.chip),
        border: Border.all(color: colors.brass.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpace.sm,
          vertical: AppSpace.xs,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: colors.brass,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.days});

  final List<DayStat> days;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final maxY = _chartMax(days);
    final interval = _yInterval(maxY);
    final last = days.length - 1;
    final label = Theme.of(context).textTheme.bodySmall;
    final tooltip = label?.copyWith(color: colors.text);
    return LineChart(
      LineChartData(
        minX: 0,
        maxX: last + 0.35,
        minY: 0,
        maxY: maxY,
        clipData: const FlClipData.all(),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: interval,
          getDrawingHorizontalLine: (_) => FlLine(
            color: colors.mist.withValues(alpha: 0.85),
            strokeWidth: 1,
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => colors.surface,
            tooltipBorder: BorderSide(color: colors.brass),
            tooltipRoundedRadius: AppRadius.control,
            tooltipPadding: const EdgeInsets.symmetric(
              horizontal: AppSpace.sm,
              vertical: AppSpace.xs,
            ),
            getTooltipItems: (spots) {
              return [
                for (final spot in spots)
                  LineTooltipItem(
                    spot.y.round().toString(),
                    tooltip ?? TextStyle(color: colors.text),
                  ),
              ];
            },
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: AppSpace.lg,
              interval: interval,
              getTitlesWidget: (value, meta) {
                final nearest = value.roundToDouble();
                if ((value - nearest).abs() > 0.01) {
                  return const SizedBox.shrink();
                }
                return Text('${nearest.toInt()}', style: label);
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              reservedSize: AppSpace.md,
              getTitlesWidget: (value, meta) {
                final index = value.round();
                if ((value - index).abs() > 0.05 ||
                    index < 0 ||
                    index >= days.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: AppSpace.xs),
                  child: Text(_dayNum(days[index].date), style: label),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var index = 0; index < days.length; index += 1)
                FlSpot(index.toDouble(), days[index].count.toDouble()),
            ],
            isCurved: true,
            preventCurveOverShooting: true,
            preventCurveOvershootingThreshold: 0,
            isStrokeCapRound: true,
            isStrokeJoinRound: true,
            color: colors.brass,
            barWidth: AppSpace.xs / 3,
            shadow: Shadow(
              color: colors.brass.withValues(alpha: 0.7),
              blurRadius: AppSpace.sm,
            ),
            dotData: FlDotData(
              getDotPainter: (spot, percent, bar, index) {
                final end = index == last;
                return FlDotCirclePainter(
                  radius: end ? AppSpace.xs * 0.8 : AppSpace.xs * 0.4,
                  color: end ? colors.brass : colors.surface,
                  strokeWidth: AppSpace.xs / 4,
                  strokeColor: colors.brass,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colors.brass.withValues(alpha: 0.45),
                  colors.brass.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChairMotif extends StatelessWidget {
  const _ChairMotif();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _ChairPainter(color: context.colors.brass));
  }
}

class _CoinsMotif extends StatelessWidget {
  const _CoinsMotif();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _CoinsPainter(color: context.colors.brass));
  }
}

class _PeopleMotif extends StatelessWidget {
  const _PeopleMotif();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _PeoplePainter(color: context.colors.brass));
  }
}

class _PeoplePainter extends CustomPainter {
  _PeoplePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final solid = Paint()..color = color.withValues(alpha: 0.9);
    final soft = Paint()..color = color.withValues(alpha: 0.4);

    void person(double cx, double scale, Paint paint) {
      canvas.drawCircle(Offset(cx, h * 0.34), w * 0.11 * scale, paint);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, h * 0.62),
            width: w * 0.28 * scale,
            height: h * 0.28 * scale,
          ),
          Radius.circular(w * 0.12),
        ),
        paint,
      );
    }

    person(w * 0.38, 0.92, soft);
    person(w * 0.62, 1, solid);
  }

  @override
  bool shouldRepaint(_PeoplePainter oldDelegate) => oldDelegate.color != color;
}

class _ChairPainter extends CustomPainter {
  _ChairPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final solid = Paint()..color = color.withValues(alpha: 0.9);
    final soft = Paint()..color = color.withValues(alpha: 0.4);
    final inset = Paint()..color = color.withValues(alpha: 0.2);
    final w = size.width;
    final h = size.height;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.3, h * 0.1, w * 0.42, h * 0.38),
        Radius.circular(w * 0.12),
      ),
      solid,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.4, h * 0.18, w * 0.22, h * 0.22),
        Radius.circular(w * 0.06),
      ),
      inset,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.16, h * 0.44, w * 0.68, h * 0.09),
        Radius.circular(w * 0.08),
      ),
      solid,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.42, h * 0.53, w * 0.16, h * 0.14),
        Radius.circular(w * 0.04),
      ),
      soft,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.2, h * 0.66, w * 0.6, h * 0.045),
        Radius.circular(w * 0.04),
      ),
      solid,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.06, h * 0.76, w * 0.24, h * 0.1),
        Radius.circular(w * 0.05),
      ),
      solid,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.38, h * 0.8, w * 0.2, h * 0.07),
        Radius.circular(w * 0.04),
      ),
      soft,
    );
  }

  @override
  bool shouldRepaint(_ChairPainter oldDelegate) => oldDelegate.color != color;
}

class _CoinsPainter extends CustomPainter {
  _CoinsPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    void stack(double cx, int count, double coinW) {
      final coinH = coinW * 0.32;
      final bottom = h * 0.78;
      for (var i = 0; i < count; i += 1) {
        final rect = Rect.fromCenter(
          center: Offset(cx, bottom - i * coinH * 0.7),
          width: coinW,
          height: coinH,
        );
        canvas.drawOval(
          rect,
          Paint()..color = color.withValues(alpha: 0.45 + (i / count) * 0.5),
        );
        canvas.drawOval(
          rect.deflate(coinH * 0.18),
          Paint()
            ..color = color.withValues(alpha: 0.35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1,
        );
      }
    }

    stack(w * 0.7, 5, w * 0.36);
    stack(w * 0.34, 3, w * 0.3);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.22, h * 0.84),
        width: w * 0.22,
        height: w * 0.08,
      ),
      Paint()..color = color.withValues(alpha: 0.75),
    );
  }

  @override
  bool shouldRepaint(_CoinsPainter oldDelegate) => oldDelegate.color != color;
}
