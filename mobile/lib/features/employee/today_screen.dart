import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/tunis_time.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/sb_refresh.dart';
import '../../core/widgets/navigation_chrome.dart';
import '../../core/widgets/sb_card.dart';
import '../../core/widgets/shimmer.dart';
import '../client_booking/booking_format.dart';
import '../staff/booking_card.dart';
import '../staff/staff_booking.dart';
import 'booking_status_actions.dart';
import 'employee_repository.dart';
import 'employee_shell.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final today = isoDate(tunisToday());
    final query = BookingsQuery(from: today, to: today);
    final bookings = ref.watch(myBookingsProvider(query));
    final greeting = switch (greetingKey(tunisNow())) {
      'afternoon' => l10n.greetingAfternoon,
      'evening' => l10n.greetingEvening,
      _ => l10n.greetingMorning,
    };
    return Scaffold(
      appBar: StaffAppBar(title: l10n.navToday),
      body: StaffPage(
        child: bookings.when(
          loading: () => const _ListSkeleton(),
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
            StaffBooking? next;
            for (final item in items) {
              if (item.isUpcoming) {
                next = item;
                break;
              }
            }
            return SbRefresh(
              onRefresh: () async {
                await holdRefresh(ref.refresh(myBookingsProvider(query).future));
              },
              child: ListView(
                physics: sbRefreshPhysics,
                padding: const EdgeInsetsDirectional.all(AppSpace.sm),
                children: [
                  Text(
                    greeting,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpace.sm),
                  SbCard(
                    razorCut: true,
                    child: next == null
                        ? Text(
                            l10n.noNextAppointment,
                            style: Theme.of(context).textTheme.titleLarge,
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.nextAppointment,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              Text(
                                '${formatIsoDate(next.date, language)} · ${next.startTime}–${next.endTime}',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              Text(
                                next.clientLabel,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(height: AppSpace.md),
                  if (items.isEmpty)
                    EmptyState(
                      title: l10n.noBookingsTitle,
                      body: l10n.noBookingsBody,
                    )
                  else
                    for (final booking in items) ...[
                      BookingCard(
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
                      ),
                      const SizedBox(height: AppSpace.sm),
                    ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsetsDirectional.all(AppSpace.sm),
      itemCount: 4,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpace.sm),
      itemBuilder: (_, _) => const BookingRowSkeleton(),
    );
  }
}
