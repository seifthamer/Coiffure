import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/tunis_time.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/sb_refresh.dart';
import '../../core/widgets/navigation_chrome.dart';
import '../../core/widgets/shimmer.dart';
import '../../core/widgets/sb_direction_icon.dart';
import '../client_booking/booking_format.dart';
import '../staff/booking_card.dart';
import 'booking_status_actions.dart';
import 'employee_repository.dart';
import 'employee_shell.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late DateTime _day = tunisToday();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final sunday = _day.subtract(Duration(days: _day.weekday % 7));
    final days = List.generate(7, (index) => sunday.add(Duration(days: index)));
    final from = isoDate(days.first);
    final to = isoDate(days.last);
    final query = BookingsQuery(from: from, to: to);
    final bookings = ref.watch(myBookingsProvider(query));
    final selected = isoDate(_day);
    return Scaffold(
      appBar: StaffAppBar(title: l10n.navCalendar),
      body: StaffPage(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpace.xs,
                AppSpace.xs,
                AppSpace.xs,
                0,
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => setState(
                      () => _day = _day.subtract(const Duration(days: 7)),
                    ),
                    icon: const SbDirectionIcon(back: true),
                  ),
                  Expanded(
                    child: Text(
                      '${formatIsoDate(from, language)} – ${formatIsoDate(to, language)}',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(
                      () => _day = _day.add(const Duration(days: 7)),
                    ),
                    icon: const SbDirectionIcon(),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 88,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpace.sm,
                ),
                itemCount: days.length,
                separatorBuilder: (_, _) => const SizedBox(width: AppSpace.xs),
                itemBuilder: (context, index) {
                  final day = days[index];
                  final value = isoDate(day);
                  final on = value == selected;
                  final colors = context.colors;
                  return Material(
                    color: on ? colors.brass : colors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.control),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      onTap: () => setState(() => _day = day),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 72,
                          minHeight: AppLayout.minTarget,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpace.xs),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                formatWeekday(day, language),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: on ? colors.ink : colors.text,
                                    ),
                              ),
                              Text(
                                '${day.day}',
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(
                                      color: on ? colors.ink : colors.text,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: bookings.when(
                loading: () => const BookingRowSkeleton(),
                error: (error, _) => SbRefreshBox(
                  onRefresh: () async {
                    await holdRefresh(ref.refresh(myBookingsProvider(query).future));
                  },
                  child: ErrorView(
                    message: apiErrorText(l10n, error),
                    onRetry: () => ref.invalidate(myBookingsProvider(query)),
                  ),
                ),
                data: (items) {
                  final visible = items
                      .where((item) => item.date == selected)
                      .toList();
                  if (visible.isEmpty) {
                    return SbRefreshBox(
                      onRefresh: () async {
                        await holdRefresh(ref.refresh(myBookingsProvider(query).future));
                      },
                      child: EmptyState(
                        title: l10n.noBookingsTitle,
                        body: l10n.noBookingsBody,
                      ),
                    );
                  }
                  return SbRefresh(
                    onRefresh: () async {
                      await holdRefresh(ref.refresh(myBookingsProvider(query).future));
                    },
                    child: ListView.separated(
                      physics: sbRefreshPhysics,
                      padding: const EdgeInsetsDirectional.all(AppSpace.sm),
                      itemCount: visible.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpace.sm),
                      itemBuilder: (context, index) {
                        final booking = visible[index];
                        return BookingCard(
                          booking: booking,
                          asPending: true,
                          onTap: () =>
                              context.push('/employee/booking', extra: booking),
                          onStatus:
                              !booking.isOpen &&
                                  (booking.status == 'confirmed' ||
                                      booking.status == 'completed')
                              ? (status) async {
                                  await changeBookingStatus(
                                    context,
                                    ref,
                                    id: booking.id,
                                    status: status,
                                  );
                                }
                              : null,
                          actions: [BookingStatusActions(booking: booking)],
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
