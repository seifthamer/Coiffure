import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/motion/haptics.dart';
import '../../core/models/user_profile.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/person_avatar.dart';
import '../../core/widgets/sb_card.dart';
import '../../core/widgets/shimmer.dart';
import 'admin_repository.dart';
import 'admin_tab.dart';
import 'section_header.dart';

class BarbersSection extends ConsumerWidget {
  const BarbersSection({super.key});

  static const _preview = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final team = ref.watch(teamProvider('active'));
    final salons = ref.watch(adminLocationsProvider);
    final names = salons.maybeWhen(
      data: (items) => {for (final salon in items) salon.id: salon.name},
      orElse: () => const <String, String>{},
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: l10n.barbersTitle,
          count: team.asData?.value.length,
          onViewAll: () {
            tick();
            ref.read(teamSegmentProvider.notifier).state = 'active';
            ref.read(adminTabProvider.notifier).state = 2;
          },
        ),
        team.when(
          loading: () => const Row(
            children: [
              Expanded(child: StatCardSkeleton()),
              SizedBox(width: AppSpace.sm),
              Expanded(child: StatCardSkeleton()),
            ],
          ),
          error: (error, _) => ErrorView(
            message: apiErrorText(l10n, error),
            onRetry: () => ref.invalidate(teamProvider('active')),
          ),
          data: (items) {
            if (items.isEmpty) {
              return EmptyState(
                title: l10n.noEmployeesTitle,
                body: l10n.noEmployeesBody,
                icon: Icons.content_cut_rounded,
              );
            }
            final preview = items.take(_preview).toList();
            final scale = MediaQuery.textScalerOf(
              context,
            ).scale(1).clamp(1.0, 1.6);
            return LayoutBuilder(
              builder: (context, constraints) {
                final cardWidth = (constraints.maxWidth - AppSpace.sm) / 2.15;
                return SizedBox(
                  height: (AppSpace.xxl * 4 + AppSpace.md) * scale,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    itemCount: preview.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpace.sm),
                    itemBuilder: (context, index) {
                      final person = preview[index];
                      final places = [
                        for (final id in person.locationIds)
                          if ((names[id] ?? '').trim().isNotEmpty) names[id]!,
                      ];
                      return SizedBox(
                        width: cardWidth,
                        child: _BarberCard(
                          person: person,
                          salon: places.join(' · '),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _BarberCard extends StatelessWidget {
  const _BarberCard({required this.person, required this.salon});

  final UserProfile person;
  final String salon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final duty = person.onDuty ? l10n.barberOnDuty : l10n.barberOff;
    final dot = person.onDuty ? colors.moss : colors.mist;
    return SbCard(
      onTap: () => context.push('/admin/employee/${person.id}'),
      semanticLabel: salon.isEmpty
          ? '${person.fullName}, $duty'
          : '${person.fullName}, $salon, $duty',
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpace.sm),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PersonAvatar(name: person.fullName, imageUrl: person.avatarUrl),
            const SizedBox(height: AppSpace.sm),
            Text(
              person.fullName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (salon.isNotEmpty) ...[
              const SizedBox(height: AppSpace.xs / 2),
              Text(
                salon,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: AppSpace.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                  child: const SizedBox.square(dimension: AppSpace.xs),
                ),
                const SizedBox(width: AppSpace.xs),
                Flexible(
                  child: Text(
                    duty,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
