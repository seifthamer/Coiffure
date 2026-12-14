import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/tunis_time.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/sb_card.dart';
import '../../core/widgets/sb_chip.dart';
import '../../core/widgets/sb_refresh.dart';
import '../../core/widgets/shimmer.dart';
import '../client_booking/booking_format.dart';
import '../employee/employee_shell.dart';
import '../staff/staff_actions.dart';
import 'admin_repository.dart';

class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  var _range = 'today';
  String? _date;

  WalletQuery get _query => _date == null
      ? (range: _range, date: null)
      : (range: 'day', date: _date);

  void _selectRange(String range) {
    setState(() {
      _range = range;
      _date = null;
    });
  }

  Future<void> _pickDate() async {
    final today = tunisToday();
    final current = DateTime.tryParse(_date ?? '') ?? today;
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isAfter(today) ? today : current,
      firstDate: DateTime(today.year - 3),
      lastDate: today,
      helpText: AppLocalizations.of(context).walletPickDate,
    );
    if (picked == null) return;
    setState(() => _date = isoDate(picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final report = ref.watch(walletProvider(_query));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.walletTitle)),
      body: StaffPage(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpace.sm,
                AppSpace.sm,
                AppSpace.sm,
                0,
              ),
              child: Wrap(
                spacing: AppSpace.xs,
                runSpacing: AppSpace.xs,
                children: [
                  SbChip(
                    label: l10n.dashboardToday,
                    selected: _date == null && _range == 'today',
                    onTap: () => _selectRange('today'),
                  ),
                  SbChip(
                    label: l10n.walletWeek,
                    selected: _date == null && _range == 'week',
                    onTap: () => _selectRange('week'),
                  ),
                  SbChip(
                    label: l10n.walletMonth,
                    selected: _date == null && _range == 'month',
                    onTap: () => _selectRange('month'),
                  ),
                  SbChip(
                    label: _date == null
                        ? l10n.walletPickDate
                        : formatIsoDate(_date!, language),
                    selected: _date != null,
                    onTap: _pickDate,
                  ),
                ],
              ),
            ),
            Expanded(
              child: report.when(
                loading: () => const Padding(
                  padding: EdgeInsetsDirectional.all(AppSpace.sm),
                  child: Column(
                    children: [
                      StatCardSkeleton(),
                      SizedBox(height: AppSpace.sm),
                      SettingsTileSkeleton(),
                      SizedBox(height: AppSpace.sm),
                      SettingsTileSkeleton(),
                    ],
                  ),
                ),
                error: (error, _) => SbRefreshBox(
                  onRefresh: () async {
                    await holdRefresh(ref.refresh(walletProvider(_query).future));
                  },
                  child: ErrorView(
                    message: apiErrorText(l10n, error),
                    onRetry: () => ref.invalidate(walletProvider(_query)),
                  ),
                ),
                data: (data) => SbRefresh(
                  onRefresh: () async {
                    await holdRefresh(ref.refresh(walletProvider(_query).future));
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
                      _BenefitCard(report: data),
                      if (data.visits == 0) ...[
                        const SizedBox(height: AppSpace.md),
                        EmptyState(
                          title: l10n.walletEmpty,
                          body: l10n.walletEmptyBody,
                          icon: Icons.account_balance_wallet_rounded,
                        ),
                      ] else ...[
                        const SizedBox(height: AppSpace.sm),
                        _FactCard(
                          label: l10n.walletVisits,
                          value: '${data.visits}',
                        ),
                        if (data.salons.isNotEmpty) ...[
                          const SizedBox(height: AppSpace.lg),
                          _Heading(l10n.walletBySalon),
                          for (final salon in data.salons) ...[
                            _ShareRow(
                              title: salon.name,
                              subtitle: salon.city,
                              visits: salon.visits,
                              amount: salon.amount,
                            ),
                            const SizedBox(height: AppSpace.xs),
                          ],
                        ],
                        if (data.barbers.isNotEmpty) ...[
                          const SizedBox(height: AppSpace.md),
                          _Heading(l10n.walletByBarber),
                          for (final barber in data.barbers) ...[
                            _ShareRow(
                              title: barber.name.trim().isEmpty
                                  ? l10n.bookingOpen
                                  : barber.name,
                              visits: barber.visits,
                              amount: barber.amount,
                            ),
                            const SizedBox(height: AppSpace.xs),
                          ],
                        ],
                        const SizedBox(height: AppSpace.md),
                        _Heading(l10n.walletDetails),
                        for (final entry in data.entries) ...[
                          _EntryRow(entry: entry),
                          const SizedBox(height: AppSpace.xs),
                        ],
                      ],
                    ],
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

class _BenefitCard extends StatelessWidget {
  const _BenefitCard({required this.report});

  final WalletReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final language = Localizations.localeOf(context).languageCode;
    final period = report.from == report.to
        ? formatIsoDate(report.from, language)
        : '${formatIsoDate(report.from, language)} – ${formatIsoDate(report.to, language)}';
    return SbCard(
      razorCut: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.walletBenefit, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpace.xs),
          Text(
            money(l10n, report.total),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: colors.brass,
            ),
          ),
          const SizedBox(height: AppSpace.xs),
          Text(period, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpace.xs),
          Text(l10n.walletHint, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _FactCard extends StatelessWidget {
  const _FactCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SbCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: colors.brass),
          ),
        ],
      ),
    );
  }
}

class _ShareRow extends StatelessWidget {
  const _ShareRow({
    required this.title,
    required this.visits,
    required this.amount,
    this.subtitle = '',
  });

  final String title;
  final String subtitle;
  final int visits;
  final num amount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return SbCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (subtitle.trim().isNotEmpty) ...[
                  const SizedBox(height: AppSpace.xs / 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: AppSpace.xs / 2),
                Text(
                  l10n.walletVisitCount(visits),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Text(
            money(l10n, amount),
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: colors.brass),
          ),
        ],
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry});

  final WalletEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final language = Localizations.localeOf(context).languageCode;
    final services = entry.services
        .map((service) => service.forLanguage(language))
        .where((name) => name.trim().isNotEmpty)
        .join(', ');
    final place = [
      entry.locationName,
      entry.employeeName.trim().isEmpty ? l10n.bookingOpen : entry.employeeName,
    ].where((part) => part.trim().isNotEmpty).join(' · ');
    return SbCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  entry.clientLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Text(
                money(l10n, entry.amount),
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: colors.brass),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            '${formatIsoDate(entry.date, language)} · ${entry.startTime}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (place.isNotEmpty) ...[
            const SizedBox(height: AppSpace.xs / 2),
            Text(place, style: Theme.of(context).textTheme.bodySmall),
          ],
          if (services.isNotEmpty) ...[
            const SizedBox(height: AppSpace.xs / 2),
            Text(services, style: Theme.of(context).textTheme.bodySmall),
          ],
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
