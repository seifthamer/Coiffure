import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/tunis_time.dart';
import '../../core/widgets/sb_button.dart';
import '../../core/widgets/sb_card.dart';
import 'booking_flow.dart';
import 'booking_format.dart';
import 'cancel_booking.dart';
import 'last_booking.dart';
import 'models.dart';
import 'widgets/booking_receipt.dart';

class BookingSuccessScreen extends ConsumerStatefulWidget {
  const BookingSuccessScreen({super.key});

  @override
  ConsumerState<BookingSuccessScreen> createState() =>
      _BookingSuccessScreenState();
}

class _BookingSuccessScreenState extends ConsumerState<BookingSuccessScreen> {
  var _cancelling = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(lastBookingProvider) != null) {
        HapticFeedback.mediumImpact();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final booking = ref.watch(lastBookingProvider);
    final start = booking == null ? null : DateTime.tryParse(booking.startAt);
    final canCancel =
        booking != null &&
        booking.status == 'confirmed' &&
        start != null &&
        canCancelAt(start, DateTime.now());
    final confirmed = booking?.status == 'confirmed';
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && context.mounted) context.go('/client');
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(confirmed ? l10n.successTitle : l10n.myBooking),
          leading: BackButton(onPressed: () => context.go('/client')),
        ),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.contentMax),
            child: ListView(
              padding: const EdgeInsetsDirectional.all(AppSpace.sm),
              children: [
                if (booking == null)
                  SbButton(
                    label: l10n.backHome,
                    onPressed: () => context.go('/client'),
                  )
                else ...[
                  if (confirmed) ...[
                    const _ConfirmedMark(),
                    const SizedBox(height: AppSpace.md),
                    Text(
                      l10n.successTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      booking.code,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(color: context.colors.brass),
                    ),
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      '${formatIsoDate(booking.date, language)} · ${booking.startTime}',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      booking.location.name,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpace.md),
                  ],
                  BookingReceipt(booking: booking),
                  const SizedBox(height: AppSpace.sm),
                  SbCard(
                    child: Column(
                      children: [
                        Text(
                          l10n.payAtSalon,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: context.colors.brass),
                        ),
                        if (confirmed) ...[
                          const SizedBox(height: AppSpace.xs),
                          Text(
                            l10n.arriveEarly,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.md),
                  SbButton(
                    label: l10n.newBooking,
                    onPressed: () => openBooking(context, ref, replace: true),
                  ),
                  const SizedBox(height: AppSpace.xs),
                  Row(
                    children: [
                      Expanded(
                        child: SbButton(
                          label: l10n.addToCalendar,
                          variant: SbButtonVariant.secondary,
                          onPressed: () => _addToCalendar(l10n, booking),
                        ),
                      ),
                      const SizedBox(width: AppSpace.xs),
                      Expanded(
                        child: SbButton(
                          label: l10n.share,
                          variant: SbButtonVariant.secondary,
                          onPressed: () => SharePlus.instance.share(
                            ShareParams(
                              text: l10n.shareBooking(
                                booking.code,
                                booking.location.name,
                                formatIsoDate(booking.date, language),
                                booking.startTime,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (canCancel) ...[
                    const SizedBox(height: AppSpace.xs),
                    SbButton(
                      label: l10n.cancelBooking,
                      variant: SbButtonVariant.ghost,
                      loading: _cancelling,
                      onPressed: _cancelling
                          ? null
                          : () async {
                              setState(() => _cancelling = true);
                              await confirmCancelBooking(context, ref, booking);
                              if (mounted) setState(() => _cancelling = false);
                            },
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _addToCalendar(
    AppLocalizations l10n,
    ClientBooking booking,
  ) async {
    final start = DateTime.tryParse(booking.startAt)?.toLocal();
    final end = DateTime.tryParse(booking.endAt)?.toLocal();
    if (start == null || end == null) return;
    await Add2Calendar.addEvent2Cal(
      Event(
        title: l10n.calendarTitle,
        description: l10n.calendarDetails(booking.code),
        location: '${booking.location.name}, ${booking.location.city}',
        startDate: start,
        endDate: end,
      ),
    );
  }
}

class _ConfirmedMark extends StatefulWidget {
  const _ConfirmedMark();

  @override
  State<_ConfirmedMark> createState() => _ConfirmedMarkState();
}

class _ConfirmedMarkState extends State<_ConfirmedMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.normal,
  );

  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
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
    final side = AppSpace.xxl * 2;
    return Center(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final progress = Curves.easeOutCubic.transform(_controller.value);
          return Transform.scale(
            scale: 0.86 + (0.14 * progress),
            child: Opacity(
              opacity: progress,
              child: Container(
                width: side,
                height: side,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.brass,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: colors.brass.withValues(alpha: 0.35),
                      blurRadius: AppSpace.sm,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.check_rounded,
                  color: colors.ink,
                  size: AppType.display,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
