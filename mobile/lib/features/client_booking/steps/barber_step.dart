import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/person_avatar.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/sb_refresh.dart';
import '../../../core/widgets/sb_card.dart';
import '../../../core/widgets/shimmer.dart';
import '../booking_flow.dart';
import '../booking_repository.dart';
import '../models.dart';

class BarberStep extends ConsumerWidget {
  const BarberStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(bookingFlowProvider);
    final salon = draft.salon;
    if (salon == null || draft.services.isEmpty) {
      return const SizedBox.shrink();
    }
    final options = ref.watch(salonBarbersProvider(salon.id));
    return options.when(
      loading: () => const _BarberSkeleton(),
      error: (error, _) => ErrorView(
        message: apiErrorText(l10n, error),
        onRetry: () => ref.invalidate(salonBarbersProvider(salon.id)),
      ),
      data: (items) {
        if (items.isEmpty) {
          return SbRefreshBox(
            onRefresh: () async {
              await holdRefresh(ref.refresh(salonBarbersProvider(salon.id).future));
            },
            child: EmptyState(title: l10n.noBarbers, body: l10n.noBarbers),
          );
        }
        return SbRefresh(
          onRefresh: () async {
            await holdRefresh(ref.refresh(salonBarbersProvider(salon.id).future));
          },
          child: ListView(
            physics: sbRefreshPhysics,
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpace.sm,
              AppSpace.xs,
              AppSpace.sm,
              AppSpace.sm,
            ),
            children: [
              if (draft.barber != null) ...[
                ChosenBarberBanner(barber: draft.barber!),
                const SizedBox(height: AppSpace.sm),
              ],
              for (final barber in items) ...[
                _BarberCard(
                  selected: draft.barber?.id == barber.id,
                  title: barber.fullName,
                  initials: initialsOf(barber.fullName),
                  avatarUrl: barber.avatarUrl,
                  onTap: () => ref
                      .read(bookingFlowProvider.notifier)
                      .selectBarber(barber),
                ),
                const SizedBox(height: AppSpace.sm),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _BarberCard extends StatelessWidget {
  const _BarberCard({
    required this.selected,
    required this.title,
    required this.initials,
    required this.onTap,
    this.avatarUrl,
  });

  final bool selected;
  final String title;
  final String initials;
  final VoidCallback? onTap;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(
            color: selected ? colors.gold : colors.mist,
            width: selected ? 2 : 1,
          ),
        ),
        child: SbCard(
          semanticLabel: title,
          onTap: onTap,
          child: Row(
            children: [
              _Avatar(initials: initials, avatarUrl: avatarUrl),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: selected ? colors.brass : colors.text,
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.xs),
              Icon(
                selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                color: selected ? colors.brass : colors.mist,
                size: AppType.title,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initials, this.avatarUrl});

  final String initials;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final resolved = resolveAvatarUrl(avatarUrl);
    final letters = Text(
      initials,
      style: Theme.of(
        context,
      ).textTheme.labelLarge?.copyWith(color: colors.ink),
    );
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: colors.gold, width: 1.5),
      ),
      child: CircleAvatar(
        radius: AppSpace.md,
        backgroundColor: colors.brass,
        child: resolved == null
            ? letters
            : ClipOval(
                child: Image.network(
                  resolved,
                  width: AppSpace.md * 2,
                  height: AppSpace.md * 2,
                  fit: BoxFit.cover,
                  headers: avatarHeaders(resolved),
                  errorBuilder: (_, _, _) => letters,
                ),
              ),
      ),
    );
  }
}

class ChosenBarberBanner extends StatelessWidget {
  const ChosenBarberBanner({required this.barber, super.key});

  final Barber barber;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return SbCard(
      semanticLabel: '${l10n.barberChosen} ${barber.fullName}',
      child: Row(
        children: [
          _Avatar(
            initials: initialsOf(barber.fullName),
            avatarUrl: barber.avatarUrl,
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.barberChosen,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  barber.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.xs),
          Icon(
            Icons.check_circle_rounded,
            color: colors.brass,
            size: AppType.title,
          ),
        ],
      ),
    );
  }
}

class _BarberSkeleton extends StatelessWidget {
  const _BarberSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsetsDirectional.all(AppSpace.sm),
      itemCount: 3,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpace.sm),
      itemBuilder: (_, _) => const BarberCardSkeleton(),
    );
  }
}
