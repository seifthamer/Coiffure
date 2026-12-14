import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/models/salon.dart';
import '../../../core/motion/haptics.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/sb_direction_icon.dart';
import '../salon_hours.dart';

/// Compact hours summary. The full week lives on [HoursDetailsScreen].
class HoursPanel extends StatelessWidget {
  const HoursPanel({required this.salon, super.key});

  final Salon salon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final open = isOpenNow(salon);
    final today = hoursToday(salon);
    final closedToday = today == null || today.closed;
    final todayLine = closedToday
        ? l10n.closedToday
        : '${today.open} – ${today.close}';
    final status = open ? l10n.openNow : l10n.closedNow;
    final statusColor = open ? colors.moss : colors.clay;
    return Semantics(
      button: true,
      label: '${l10n.openingHours}. $todayLine. $status. ${l10n.seeDetails}',
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: colors.mist),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            tick();
            context.push('/client/hours', extra: salon);
          },
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpace.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const _Mark(icon: Icons.schedule_rounded),
                    const SizedBox(width: AppSpace.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.openingHours,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppSpace.xs / 2),
                          Text(
                            todayLine,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.sm),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: _StatusPill(label: status, color: statusColor),
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.brass.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppRadius.control),
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpace.sm,
                      vertical: AppSpace.xs,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.seeDetails,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(color: colors.brass),
                          ),
                        ),
                        const SizedBox(width: AppSpace.xs),
                        SbDirectionIcon(
                          color: colors.brass,
                          size: AppType.body,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpace.sm,
          vertical: AppSpace.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: const SizedBox.square(dimension: AppSpace.xs),
            ),
            const SizedBox(width: AppSpace.xs),
            Text(
              label,
              maxLines: 1,
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: AppLayout.minTarget,
      height: AppLayout.minTarget,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.brass.withValues(alpha: 0.16),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: colors.brass),
    );
  }
}
