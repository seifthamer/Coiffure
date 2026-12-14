import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/catalog/salon_services.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/models/salon.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/sb_refresh.dart';
import '../../../core/widgets/sb_card.dart';
import '../../../core/widgets/sb_direction_icon.dart';
import '../../../core/widgets/shimmer.dart';
import '../../auth/auth_repository.dart';
import '../booking_flow.dart';
import '../booking_repository.dart';
import '../models.dart';
import '../widgets/salon_contact_card.dart';
import 'salon_step.dart';

class ServicesStep extends ConsumerStatefulWidget {
  const ServicesStep({super.key});

  @override
  ConsumerState<ServicesStep> createState() => _ServicesStepState();
}

class _ServicesStepState extends ConsumerState<ServicesStep> {
  String _category = 'haircuts';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final salon = ref.watch(bookingFlowProvider.select((draft) => draft.salon));
    if (salon == null) return const SalonStep();
    final salonCount = ref.watch(salonsProvider).asData?.value.length ?? 0;
    final services = ref.watch(servicesProvider);
    final selected = ref.watch(
      bookingFlowProvider.select(
        (draft) => draft.services.map((service) => service.id).toSet(),
      ),
    );
    return services.when(
      loading: () => const _ServiceSkeleton(),
      error: (error, _) => ErrorView(
        message: apiErrorText(l10n, error),
        onRetry: () => ref.invalidate(servicesProvider),
      ),
      data: (items) {
        final visible =
            items.where((service) => service.category == _category).toList()
              ..sort(
                (a, b) => a.name
                    .forLanguage(language)
                    .compareTo(b.name.forLanguage(language)),
              );
        return SbRefresh(
          onRefresh: () async {
            await holdRefresh(ref.refresh(servicesProvider.future));
            await holdRefresh(ref.refresh(salonsProvider.future));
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
              _SalonLine(
                salon: salon,
                action: salonCount > 1 ? l10n.changeSalon : '',
                onTap: salonCount > 1 ? () => showSalonPicker(context) : null,
              ),
              const SizedBox(height: AppSpace.sm),
              SalonContactCard(salon: salon),
              const SizedBox(height: AppSpace.sm),
              SizedBox(
                height:
                    118 *
                    MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.25),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: salonServiceCategories.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpace.xs),
                  itemBuilder: (context, index) {
                    final category = salonServiceCategories[index];
                    return _CategoryTile(
                      label: salonCategoryLabel(l10n, category),
                      image: salonCategoryImage(category),
                      selected: category == _category,
                      onTap: () => setState(() => _category = category),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpace.sm),
              if (visible.isEmpty)
                EmptyState(title: l10n.noServices, body: l10n.noServices)
              else
                for (final service in visible) ...[
                  _Selectable(
                    selected: selected.contains(service.id),
                    child: SbCard(
                      semanticLabel: service.name.forLanguage(language),
                      onTap: () => ref
                          .read(bookingFlowProvider.notifier)
                          .toggleService(service),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: AppLayout.minTarget,
                        ),
                        child: Row(
                          children: [
                            _ServicePhoto(
                              image: salonCategoryImage(_category),
                              selected: selected.contains(service.id),
                            ),
                            const SizedBox(width: AppSpace.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    service.name.forLanguage(language),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleLarge,
                                  ),
                                  Text(
                                    '${l10n.durationMinutes(service.durationMin)} · ${l10n.priceAmount(formatAmount(service.price))}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              selected.contains(service.id)
                                  ? Icons.check_circle_rounded
                                  : Icons.circle_outlined,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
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

class _SalonLine extends StatelessWidget {
  const _SalonLine({required this.salon, required this.action, this.onTap});

  final Salon salon;
  final String action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SbCard(
      semanticLabel: salon.name,
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(salon.name, style: Theme.of(context).textTheme.titleLarge),
                Text(salon.city, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          if (action.isNotEmpty)
            Text(
              action,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: context.colors.brass),
            ),
          if (onTap != null) SbDirectionIcon(color: context.colors.brass),
        ],
      ),
    );
  }
}

Future<void> showSalonPicker(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) {
      final height = MediaQuery.sizeOf(context).height * 0.85;
      return SizedBox(
        height: height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpace.sm,
                AppSpace.xs,
                AppSpace.sm,
                AppSpace.xs,
              ),
              child: Text(
                l10n.stepSalon,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            Expanded(child: SalonStep(onSelected: () => Navigator.pop(context))),
          ],
        ),
      );
    },
  );
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.label,
    required this.image,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String image;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.control);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? colors.gold : colors.mist,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 168,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  image,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppPalette.brassLight.withValues(alpha: 0),
                        AppPalette.photoScrim(),
                      ],
                      stops: const [0.4, 1],
                    ),
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.bottomStart,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(AppSpace.xs),
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: selected ? colors.gold : AppPalette.boneLight,
                      ),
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

class _ServicePhoto extends StatelessWidget {
  const _ServicePhoto({required this.image, required this.selected});

  final String image;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(
          color: selected ? colors.gold : colors.mist,
          width: selected ? 2 : 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.control - 1),
        child: Image.asset(
          image,
          width: 64,
          height: 64,
          fit: BoxFit.cover,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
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

class _ServiceSkeleton extends StatelessWidget {
  const _ServiceSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsetsDirectional.all(AppSpace.sm),
      itemCount: 4,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpace.sm),
      itemBuilder: (_, _) => const ServiceTileSkeleton(),
    );
  }
}
