import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/models/salon.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/pole_stripe_painter.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/sb_refresh.dart';
import '../../../core/widgets/sb_card.dart';
import '../../../core/widgets/shimmer.dart';
import '../../auth/auth_repository.dart';
import '../booking_flow.dart';
import '../salon_hours.dart';

class SalonStep extends ConsumerWidget {
  const SalonStep({this.onSelected, super.key});

  final VoidCallback? onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final salons = ref.watch(salonsProvider);
    final selectedId = ref.watch(
      bookingFlowProvider.select((draft) => draft.salon?.id),
    );
    return salons.when(
      loading: () => const _SalonSkeleton(),
      error: (error, _) => ErrorView(
        message: apiErrorText(l10n, error),
        onRetry: () => ref.invalidate(salonsProvider),
      ),
      data: (items) => SbRefresh(
        onRefresh: () async {
          await holdRefresh(ref.refresh(salonsProvider.future));
        },
        child: ListView.separated(
          physics: sbRefreshPhysics,
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpace.sm,
            AppSpace.xs,
            AppSpace.sm,
            AppSpace.sm,
          ),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpace.sm),
          itemBuilder: (context, index) {
            final salon = items[index];
            final open = isOpenNow(salon);
            final selected = salon.id == selectedId;
            return _Selectable(
              selected: selected,
              child: SbCard(
                semanticLabel: salon.name,
                onTap: () {
                  ref.read(bookingFlowProvider.notifier).selectSalon(salon);
                  onSelected?.call();
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 72,
                      child: PoleStripeBackdrop(
                        child: Align(
                          alignment: AlignmentDirectional.bottomStart,
                          child: Padding(
                            padding: const EdgeInsetsDirectional.all(
                              AppSpace.xs,
                            ),
                            child: Text(
                              salon.name,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.sm),
                    Text(
                      '${salon.address}, ${salon.city}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Text(
                      _hoursLine(salon, l10n),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpace.xs),
                    Wrap(
                      spacing: AppSpace.xs,
                      runSpacing: AppSpace.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _Badge(
                          label: open ? l10n.openNow : l10n.closedNow,
                          open: open,
                        ),
                        _CallButton(phone: salon.phone, label: l10n.callSalon),
                        IconButton(
                          tooltip: l10n.directions,
                          onPressed: () {
                            final query = Uri.encodeComponent(
                              '${salon.address}, ${salon.city}',
                            );
                            launchUrl(
                              Uri.parse(
                                'https://www.google.com/maps/search/?api=1&query=$query',
                              ),
                              mode: LaunchMode.externalApplication,
                            );
                          },
                          icon: const Icon(Icons.near_me_rounded),
                          constraints: const BoxConstraints(
                            minWidth: AppLayout.minTarget,
                            minHeight: AppLayout.minTarget,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CallButton extends StatelessWidget {
  const _CallButton({required this.phone, required this.label});

  final String phone;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return TextButton.icon(
      style: TextButton.styleFrom(
        minimumSize: const Size(AppLayout.minTarget, AppLayout.minTarget),
        foregroundColor: colors.brass,
      ),
      onPressed: phone.isEmpty
          ? null
          : () => launchUrl(Uri(scheme: 'tel', path: phone)),
      icon: const Icon(Icons.call_outlined),
      label: Text(label),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.open});

  final String label;
  final bool open;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = open ? colors.moss : colors.clay;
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
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
        ),
      ),
    );
  }
}

String _hoursLine(Salon salon, AppLocalizations l10n) {
  final hour = hoursToday(salon);
  if (hour == null || hour.closed) return l10n.closedNow;
  return '${hour.open}–${hour.close}';
}

class _Selectable extends StatelessWidget {
  const _Selectable({required this.selected, required this.child});

  final bool selected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: selected
              ? context.colors.gold
              : context.colors.mist.withValues(alpha: 0),
          width: 2,
        ),
      ),
      child: child,
    );
  }
}

class _SalonSkeleton extends StatelessWidget {
  const _SalonSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsetsDirectional.all(AppSpace.sm),
      itemCount: 4,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpace.sm),
      itemBuilder: (_, _) => const SalonCardSkeleton(),
    );
  }
}
