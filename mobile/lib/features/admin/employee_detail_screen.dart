import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/sb_refresh.dart';
import '../../core/widgets/shimmer.dart';
import '../employee/availability_rules.dart';
import '../employee/employee_shell.dart';
import '../staff/booking_card.dart';
import 'admin_repository.dart';

class EmployeeDetailScreen extends ConsumerWidget {
  const EmployeeDetailScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final detail = ref.watch(_detailProvider(id));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navTeam)),
      body: StaffPage(
        child: detail.when(
          loading: () => const BookingRowSkeleton(),
          error: (error, _) => SbRefreshBox(
            onRefresh: () async {
              await holdRefresh(ref.refresh(_detailProvider(id).future));
            },
            child: ErrorView(
              message: apiErrorText(l10n, error),
              onRetry: () => ref.invalidate(_detailProvider(id)),
            ),
          ),
          data: (data) => SbRefresh(
            onRefresh: () async {
              await holdRefresh(ref.refresh(_detailProvider(id).future));
            },
            child: ListView(
              physics: sbRefreshPhysics,
              padding: const EdgeInsetsDirectional.all(AppSpace.sm),
              children: [
                Text(
                  data.employee.fullName,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Text(
                  data.employee.phone,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: AppSpace.md),
                Text(
                  l10n.employeeAvailability,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                for (final day in data.availability.where(
                  (item) => item.ranges.isNotEmpty,
                ))
                  Text(
                    '${DateFormat.EEEE(language).format(DateTime(2023, 1, 1).add(Duration(days: day.weekday)))} · ${hoursLabel(day.ranges)}',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                const SizedBox(height: AppSpace.md),
                Text(
                  l10n.upcomingBookings,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpace.xs),
                if (data.bookings.isEmpty)
                  Text(l10n.noBookingsBody)
                else
                  for (final booking in data.bookings) ...[
                    BookingCard(booking: booking),
                    const SizedBox(height: AppSpace.sm),
                  ],
                const SizedBox(height: AppSpace.sm),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final _detailProvider = FutureProvider.autoDispose.family((ref, String id) {
  return ref.watch(adminRepositoryProvider).employee(id);
});
