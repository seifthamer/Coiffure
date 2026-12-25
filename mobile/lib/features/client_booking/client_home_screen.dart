import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/models/salon.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/responsive.dart';
import '../../core/utils/tunis_time.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/sb_refresh.dart';
import '../../core/widgets/sb_button.dart';
import '../../core/widgets/sb_card.dart';
import '../staff/staff_actions.dart';
import '../auth/auth_repository.dart';
import '../settings/preferences.dart';
import 'booking_flow.dart';
import 'booking_format.dart';
import 'last_booking.dart';
import 'widgets/salon_contact_card.dart';

final clientTabProvider = StateProvider<int>((ref) => 0);

const _visitImage = 'assets/images/salon_haircuts.jpg';
const _galleryImages = [
  'assets/images/gallery_01.jpg',
  'assets/images/gallery_02.jpg',
  'assets/images/gallery_03.jpg',
  'assets/images/gallery_04.jpg',
  'assets/images/gallery_05.jpg',
  'assets/images/gallery_06.jpg',
  'assets/images/gallery_07.jpg',
  'assets/images/gallery_08.jpg',
];
const _salonImages = [
  'assets/images/salon_home_hero.jpg',
  'assets/images/salon_styling.jpg',
  'assets/images/salon_color.jpg',
  'assets/images/salon_bridal.jpg',
];

class ClientHomeScreen extends ConsumerWidget {
  const ClientHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final booking = ref.watch(lastBookingProvider);
    final upcoming = booking != null && booking.isUpcoming ? booking : null;
    final salons = ref.watch(salonsProvider);
    final remembered = ref.watch(rememberedSalonProvider);
    final greeting = switch (greetingKey(tunisNow())) {
      'afternoon' => l10n.greetingAfternoon,
      'evening' => l10n.greetingEvening,
      _ => l10n.greetingMorning,
    };
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: ResponsiveCenter(
        child: salons.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => SbRefreshBox(
            onRefresh: () async {
              await holdRefresh(ref.refresh(salonsProvider.future));
            },
            child: ErrorView(
              message: apiErrorText(l10n, error),
              onRetry: () => ref.invalidate(salonsProvider),
            ),
          ),
          data: (items) {
            final selected = _selectedSalon(items, remembered);
            return SbRefresh(
              onRefresh: () async {
                await holdRefresh(ref.refresh(salonsProvider.future));
              },
              child: ListView(
                physics: sbRefreshPhysics,
                padding: const EdgeInsetsDirectional.all(AppSpace.sm),
                children: [
                  _WelcomeBanner(greeting: greeting, hint: l10n.bookHint),
                  const SizedBox(height: AppSpace.md),
                  if (items.length > 1) ...[
                    Text(
                      l10n.chooseSalon,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpace.xs),
                    SizedBox(
                      height:
                          148 *
                          MediaQuery.textScalerOf(
                            context,
                          ).scale(1).clamp(1, 1.2),
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: items.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppSpace.xs),
                        itemBuilder: (context, index) {
                          final salon = items[index];
                          return _SalonChoice(
                            salon: salon,
                            image: _salonImages[index % _salonImages.length],
                            selected: salon.id == selected?.id,
                            onTap: () => ref
                                .read(rememberedSalonProvider.notifier)
                                .remember(salon.id),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpace.md),
                  ],
                  if (selected != null) ...[
                    SalonContactCard(salon: selected),
                    const SizedBox(height: AppSpace.md),
                  ],
                  SbButton(
                    label: l10n.bookNow,
                    onPressed: selected == null
                        ? null
                        : () => openBooking(context, ref, salon: selected),
                  ),
                  if (upcoming != null) ...[
                    const SizedBox(height: AppSpace.md),
                    Text(
                      l10n.upcomingTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpace.xs),
                    SbCard(
                      semanticLabel: l10n.upcomingTitle,
                      onTap: () =>
                          ref.read(clientTabProvider.notifier).state = 1,
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              AppRadius.control,
                            ),
                            child: Image.asset(
                              _visitImage,
                              width: 76,
                              height: 76,
                              fit: BoxFit.cover,
                              excludeFromSemantics: true,
                            ),
                          ),
                          const SizedBox(width: AppSpace.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${formatIsoDate(upcoming.date, language)} · ${upcoming.startTime}–${upcoming.endTime}',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                Text(
                                  statusLabel(l10n, upcoming.status),
                                  style: Theme.of(context).textTheme.labelLarge
                                      ?.copyWith(
                                        color: statusColor(
                                          context.colors,
                                          upcoming.status,
                                        ),
                                      ),
                                ),
                                Text(
                                  upcoming.employeeName,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                                Text(
                                  upcoming.location.name,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Salon? _selectedSalon(List<Salon> items, String? remembered) {
    if (items.length == 1) return items.first;
    for (final salon in items) {
      if (salon.id == remembered) return salon;
    }
    return null;
  }
}

class _WelcomeBanner extends StatefulWidget {
  const _WelcomeBanner({required this.greeting, required this.hint});

  final String greeting;
  final String hint;

  @override
  State<_WelcomeBanner> createState() => _WelcomeBannerState();
}

class _WelcomeBannerState extends State<_WelcomeBanner> {
  final _page = PageController();
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) => _advance());
  }

  void _advance() {
    if (!mounted || !_page.hasClients || _galleryImages.length < 2) return;
    final next = (_index + 1) % _galleryImages.length;
    _page.animateToPage(
      next,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.card);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: radius,
          child: SizedBox(
            height: 300,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                PageView.builder(
                  controller: _page,
                  itemCount: _galleryImages.length,
                  onPageChanged: (index) => setState(() => _index = index),
                  itemBuilder: (context, index) {
                    return Image.asset(
                      _galleryImages[index],
                      fit: BoxFit.cover,
                      width: double.infinity,
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) =>
                          ColoredBox(color: context.colors.mist),
                    );
                  },
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: context.colors.bone.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(AppRadius.chip),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: _SlideDots(
                          count: _galleryImages.length,
                          index: _index,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        Container(
          width: 36,
          height: 2,
          decoration: BoxDecoration(
            color: context.colors.gold,
            borderRadius: BorderRadius.circular(AppRadius.chip),
          ),
        ),
        const SizedBox(height: AppSpace.xs),
        Text(
          widget.greeting,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: AppSpace.xs),
        Text(widget.hint, style: Theme.of(context).textTheme.bodyLarge),
      ],
    );
  }
}

class _SlideDots extends StatelessWidget {
  const _SlideDots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: AppMotion.fast,
            margin: const EdgeInsetsDirectional.only(end: 5),
            width: i == index ? 16 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == index
                  ? AppPalette.white
                  : AppPalette.white.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(AppRadius.chip),
            ),
          ),
      ],
    );
  }
}

class _SalonChoice extends StatelessWidget {
  const _SalonChoice({
    required this.salon,
    required this.image,
    required this.selected,
    required this.onTap,
  });

  final Salon salon;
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
      label: salon.name,
      child: Material(
        color: colors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? colors.gold : colors.mist,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 176,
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
                      stops: const [0.35, 1],
                    ),
                  ),
                ),
                if (selected)
                  Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(AppSpace.xs),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.surface,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check_circle_rounded,
                          color: colors.brass,
                        ),
                      ),
                    ),
                  ),
                Align(
                  alignment: AlignmentDirectional.bottomStart,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(AppSpace.xs),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          salon.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(color: AppPalette.white),
                        ),
                        Text(
                          salon.city,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppPalette.white),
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
