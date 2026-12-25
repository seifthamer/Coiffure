import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/motion/haptics.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/sb_card.dart';
import 'preferences.dart';

class PreferencesPanel extends ConsumerWidget {
  const PreferencesPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    final theme = ref.watch(themeModeProvider);
    final scale = ref.watch(textScaleProvider);
    final haptics = ref.watch(hapticsProvider);
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpace.xs,
            0,
            AppSpace.xs,
            AppSpace.xs,
          ),
          child: Text(
            l10n.preferencesTitle.toUpperCase(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.text.withValues(alpha: 0.55),
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
            ),
          ),
        ),
        SbCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Heading(
                icon: Icons.translate_rounded,
                label: l10n.languageLabel,
              ),
              const SizedBox(height: AppSpace.xs),
              _ChoiceRail(
                choices: [
                  _Choice(
                    label: l10n.frenchLabel,
                    mark: l10n.languageShortFr,
                    selected: locale.languageCode == 'fr',
                    onTap: () => ref
                        .read(localeProvider.notifier)
                        .setLocale(const Locale('fr')),
                  ),
                  _Choice(
                    label: l10n.englishLabel,
                    mark: l10n.languageShortEn,
                    selected: locale.languageCode == 'en',
                    onTap: () => ref
                        .read(localeProvider.notifier)
                        .setLocale(const Locale('en')),
                  ),
                  _Choice(
                    label: l10n.arabicLabel,
                    mark: l10n.languageShortAr,
                    selected: locale.languageCode == 'ar',
                    onTap: () => ref
                        .read(localeProvider.notifier)
                        .setLocale(const Locale('ar')),
                  ),
                ],
              ),
              const _Rule(),
              _Heading(icon: Icons.palette_rounded, label: l10n.themeLabel),
              const SizedBox(height: AppSpace.xs),
              _ChoiceRail(
                choices: [
                  _Choice(
                    label: l10n.themeLight,
                    icon: Icons.light_mode_rounded,
                    selected: theme == ThemeMode.light,
                    onTap: () => ref
                        .read(themeModeProvider.notifier)
                        .setTheme(ThemeMode.light),
                  ),
                  _Choice(
                    label: l10n.themeDark,
                    icon: Icons.dark_mode_rounded,
                    selected: theme == ThemeMode.dark,
                    onTap: () => ref
                        .read(themeModeProvider.notifier)
                        .setTheme(ThemeMode.dark),
                  ),
                  _Choice(
                    label: l10n.themeSystem,
                    icon: Icons.brightness_auto_rounded,
                    selected: theme == ThemeMode.system,
                    onTap: () => ref
                        .read(themeModeProvider.notifier)
                        .setTheme(ThemeMode.system),
                  ),
                ],
              ),
              const _Rule(),
              _Heading(
                icon: Icons.format_size_rounded,
                label: l10n.textSizeLabel,
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                l10n.textSample,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: colors.brass,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                children: [
                  Icon(
                    Icons.text_fields_rounded,
                    size: AppType.bodySm,
                    color: colors.text,
                  ),
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: colors.brass,
                        inactiveTrackColor: colors.mist,
                        thumbColor: colors.brass,
                        overlayColor: colors.brass.withValues(alpha: 0.16),
                        trackHeight: AppSpace.xs / 2,
                      ),
                      child: Slider(
                        value: scale,
                        min: 0.9,
                        max: 1.3,
                        divisions: 4,
                        onChanged: (value) {
                          tick();
                          ref.read(textScaleProvider.notifier).setScale(value);
                        },
                      ),
                    ),
                  ),
                  Icon(
                    Icons.text_fields_rounded,
                    size: AppType.title,
                    color: colors.brass,
                  ),
                ],
              ),
              const _Rule(),
              Row(
                children: [
                  _Mark(icon: Icons.vibration_rounded, tint: colors.brass),
                  const SizedBox(width: AppSpace.sm),
                  Expanded(
                    child: Text(
                      l10n.hapticsLabel,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                  Switch(
                    value: haptics,
                    onChanged: (value) {
                      tick();
                      ref.read(hapticsProvider.notifier).setEnabled(value);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: context.colors.brass, size: AppType.body),
        const SizedBox(width: AppSpace.xs),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
      ],
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
      child: Divider(height: 1, color: context.colors.mist),
    );
  }
}

class _Choice {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.mark,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final String? mark;
}

class _ChoiceRail extends StatelessWidget {
  const _ChoiceRail({required this.choices});

  final List<_Choice> choices;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final tight = scale >= 1.45 || constraints.maxWidth < 300;
        final tiles = [
          for (final choice in choices)
            _ChoiceTile(choice: choice, wide: tight),
        ];
        if (tight) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < tiles.length; i += 1) ...[
                if (i > 0) const SizedBox(height: AppSpace.xs),
                tiles[i],
              ],
            ],
          );
        }
        return DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.bone,
            borderRadius: BorderRadius.circular(AppRadius.control),
            border: Border.all(color: context.colors.mist),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpace.xs / 2),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [for (final tile in tiles) Expanded(child: tile)],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({required this.choice, required this.wide});

  final _Choice choice;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final ink = choice.selected ? colors.ink : colors.text;
    final accent = choice.selected ? colors.ink : colors.brass;
    final radius = BorderRadius.circular(AppRadius.control);
    final outline = wide && !choice.selected
        ? colors.mist
        : colors.surface.withValues(alpha: 0);
    return Semantics(
      button: true,
      selected: choice.selected,
      label: choice.label,
      child: Material(
        color: choice.selected
            ? colors.brass
            : colors.surface.withValues(alpha: 0),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: outline),
        ),
        child: InkWell(
          onTap: () {
            tick();
            choice.onTap();
          },
          borderRadius: radius,
          child: AnimatedContainer(
            duration: reduce ? Duration.zero : AppMotion.fast,
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(minHeight: AppLayout.minTarget),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpace.xs,
              vertical: AppSpace.xs,
            ),
            child: wide
                ? Row(
                    children: [
                      if (choice.icon != null)
                        Icon(choice.icon, color: accent, size: AppType.title),
                      if (choice.mark != null)
                        Text(
                          choice.mark!,
                          style: Theme.of(
                            context,
                          ).textTheme.titleLarge?.copyWith(color: accent),
                        ),
                      const SizedBox(width: AppSpace.sm),
                      Expanded(
                        child: Text(
                          choice.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(
                            context,
                          ).textTheme.labelLarge?.copyWith(color: ink),
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (choice.icon != null)
                        Icon(choice.icon, color: accent, size: AppType.title),
                      if (choice.mark != null)
                        Text(
                          choice.mark!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(
                            context,
                          ).textTheme.titleLarge?.copyWith(color: accent),
                        ),
                      const SizedBox(height: AppSpace.xs / 2),
                      Text(
                        choice.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: ink),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.icon, required this.tint});

  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSpace.xl,
      height: AppSpace.xl,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Icon(icon, color: tint, size: AppType.title),
    );
  }
}
