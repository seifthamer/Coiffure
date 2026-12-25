import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/catalog/salon_services.dart';
import '../../../core/widgets/service_thumb.dart';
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
  String? _sectionFilter;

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
            items.where((service) {
              final filter = _sectionFilter;
              if (filter == null) return true;
              return service.section == filter;
            }).toList()
              ..sort((a, b) {
                final byCategory = _categoryRank(a.category).compareTo(
                  _categoryRank(b.category),
                );
                if (byCategory != 0) return byCategory;
                return compareSalonServices(
                  section: a.section,
                  sortOrder: a.sortOrder,
                  name: a.name.forLanguage(language),
                  otherSection: b.section,
                  otherSortOrder: b.sortOrder,
                  otherName: b.name.forLanguage(language),
                );
              });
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
              LayoutBuilder(
                builder: (context, constraints) {
                  final buttonWidth = (constraints.maxWidth - AppSpace.sm) / 2;
                  final filters = <(String, String)>[
                    ('piercing', l10n.sectionPiercing),
                    ('permanentMakeup', l10n.sectionPermanentMakeup),
                    ('hairStyling', l10n.sectionHairStyling),
                    ('hairTreatments', l10n.sectionHairTreatments),
                    ('hairCuts', l10n.sectionHairCuts),
                  ];
                  return Wrap(
                    spacing: AppSpace.sm,
                    runSpacing: AppSpace.sm,
                    children: [
                      SizedBox(
                        width: buttonWidth,
                        child: _FilterButton(
                          label: l10n.filterAll,
                          selected: _sectionFilter == null,
                          onTap: () => setState(() => _sectionFilter = null),
                        ),
                      ),
                      for (final filter in filters)
                        SizedBox(
                          width: buttonWidth,
                          child: _FilterButton(
                            label: filter.$2,
                            selected: _sectionFilter == filter.$1,
                            onTap: () => _toggleFilter(filter.$1),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpace.sm),
              if (visible.isEmpty)
                EmptyState(title: l10n.noServices, body: l10n.noServices)
              else
                ..._serviceTiles(
                  context,
                  visible,
                  selected,
                  language,
                  l10n,
                ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _serviceTiles(
    BuildContext context,
    List<ServiceOffer> visible,
    Set<String> selected,
    String language,
    AppLocalizations l10n,
  ) {
    final tiles = <Widget>[];
    for (var index = 0; index < visible.length; index++) {
      final service = visible[index];
      final description = service.description.forLanguage(language).trim();
      final previous = index == 0 ? null : visible[index - 1];
      final sectionChanged =
          service.section.isNotEmpty &&
          (previous == null || previous.section != service.section);
      final categoryChanged =
          previous == null || previous.category != service.category;
      if (sectionChanged) {
        tiles.add(_SectionTitle(salonSectionLabel(l10n, service.section)));
      } else if (_sectionFilter == null &&
          categoryChanged &&
          service.section.isEmpty) {
        tiles.add(_SectionTitle(salonCategoryLabel(l10n, service.category)));
      }
      final picked = selected.contains(service.id);
      tiles.add(
        _Selectable(
          selected: picked,
          child: SbCard(
            semanticLabel: service.name.forLanguage(language),
            onTap: () => ref
                .read(bookingFlowProvider.notifier)
                .toggleService(service),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppLayout.minTarget),
              child: Row(
                children: [
                  _ServicePhoto(
                    image: service.image,
                    category: service.category,
                    selected: picked,
                  ),
                  const SizedBox(width: AppSpace.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          service.name.forLanguage(language),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        if (description.isNotEmpty)
                          Text(
                            description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        Text(
                          '${l10n.durationMinutes(service.durationMin)} · ${servicePriceLabel(l10n, service)}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    picked
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      tiles.add(const SizedBox(height: AppSpace.sm));
    }
    return tiles;
  }

  void _toggleFilter(String section) {
    setState(() {
      _sectionFilter = _sectionFilter == section ? null : section;
    });
  }
}

int _categoryRank(String category) {
  final index = salonServiceCategories.indexOf(category);
  return index < 0 ? salonServiceCategories.length : index;
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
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
            color: selected ? colors.brass : colors.mist,
            width: selected ? 0 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: selected ? AppPalette.goldGradient : null,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppLayout.minTarget,
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpace.sm,
                  vertical: AppSpace.xs,
                ),
                child: Center(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: selected ? colors.ink : colors.text,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        top: AppSpace.xs,
        bottom: AppSpace.sm,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: context.colors.brass,
          letterSpacing: 0.4,
        ),
      ),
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

class _ServicePhoto extends StatelessWidget {
  const _ServicePhoto({
    required this.image,
    required this.category,
    required this.selected,
  });

  final String image;
  final String category;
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
      child: ServiceThumb(image: image, category: category),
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
