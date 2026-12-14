import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/motion/haptics.dart';
import '../../core/network/dio_client.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';

class LocaleController extends Notifier<Locale> {
  static const _key = 'locale';

  @override
  Locale build() {
    final code = ref.watch(sharedPreferencesProvider).getString(_key);
    return switch (code) {
      'en' => const Locale('en'),
      'ar' => const Locale('ar'),
      _ => const Locale('fr'),
    };
  }

  Future<void> setLocale(Locale locale) async {
    await ref
        .read(sharedPreferencesProvider)
        .setString(_key, locale.languageCode);
    state = locale;
  }
}

final localeProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

class ThemeController extends Notifier<ThemeMode> {
  static const _key = 'theme';

  @override
  ThemeMode build() {
    return switch (ref.watch(sharedPreferencesProvider).getString(_key)) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
  }

  Future<void> setTheme(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
      ThemeMode.light => 'light',
    };
    await ref.read(sharedPreferencesProvider).setString(_key, value);
    state = mode;
  }
}

final themeModeProvider = NotifierProvider<ThemeController, ThemeMode>(
  ThemeController.new,
);

class TextScaleController extends Notifier<double> {
  static const _key = 'text_scale';

  @override
  double build() {
    final stored = ref.watch(sharedPreferencesProvider).getDouble(_key);
    if (stored == null) return 1;
    return stored.clamp(0.9, 1.3);
  }

  Future<void> setScale(double value) async {
    final next = value.clamp(0.9, 1.3);
    await ref.read(sharedPreferencesProvider).setDouble(_key, next);
    state = next;
  }
}

final textScaleProvider = NotifierProvider<TextScaleController, double>(
  TextScaleController.new,
);

class HapticsController extends Notifier<bool> {
  static const _key = 'haptics';

  @override
  bool build() {
    return ref.watch(sharedPreferencesProvider).getBool(_key) ?? true;
  }

  Future<void> setEnabled(bool value) async {
    await ref.read(sharedPreferencesProvider).setBool(_key, value);
    state = value;
  }
}

final hapticsProvider = NotifierProvider<HapticsController, bool>(
  HapticsController.new,
);

class LastRoleController extends Notifier<String?> {
  static const _key = 'last_role';

  @override
  String? build() => ref.watch(sharedPreferencesProvider).getString(_key);

  Future<void> remember(String role) async {
    await ref.read(sharedPreferencesProvider).setString(_key, role);
    state = role;
  }
}

final lastRoleProvider = NotifierProvider<LastRoleController, String?>(
  LastRoleController.new,
);

class RememberedSalonController extends Notifier<String?> {
  static const _key = 'client_salon_id';

  @override
  String? build() => ref.watch(sharedPreferencesProvider).getString(_key);

  Future<void> remember(String id) async {
    await ref.read(sharedPreferencesProvider).setString(_key, id);
    state = id;
  }
}

final rememberedSalonProvider =
    NotifierProvider<RememberedSalonController, String?>(
      RememberedSalonController.new,
    );

class StaffDoorController extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? role) => state = role;
}

final staffDoorProvider = NotifierProvider<StaffDoorController, String?>(
  StaffDoorController.new,
);

class LanguageMenu extends ConsumerWidget {
  const LanguageMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final code = ref.watch(localeProvider).languageCode;
    final current = _languageChoice(l10n, code);
    final choices = [
      _languageChoice(l10n, 'fr'),
      _languageChoice(l10n, 'en'),
      _languageChoice(l10n, 'ar'),
    ];
    return PopupMenuButton<String>(
      tooltip: l10n.changeLanguage,
      initialValue: current.code,
      color: colors.surface,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        side: BorderSide(color: colors.mist),
      ),
      onSelected: (value) {
        if (value == code) return;
        tick();
        ref.read(localeProvider.notifier).setLocale(Locale(value));
      },
      itemBuilder: (context) {
        return [
          for (final choice in choices)
            PopupMenuItem<String>(
              value: choice.code,
              child: _LanguageRow(
                choice: choice,
                selected: choice.code == code,
              ),
            ),
        ];
      },
      child: Semantics(
        button: true,
        label: l10n.changeLanguage,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppLayout.minTarget,
            minHeight: AppLayout.minTarget,
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpace.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Flag(current.flag),
                const SizedBox(width: AppSpace.xs),
                Text(
                  current.mark,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(color: colors.brass),
                ),
                Icon(Icons.arrow_drop_down_rounded, color: colors.brass),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageChoice {
  const _LanguageChoice({
    required this.code,
    required this.flag,
    required this.mark,
    required this.label,
  });

  final String code;
  final String flag;
  final String mark;
  final String label;
}

_LanguageChoice _languageChoice(AppLocalizations l10n, String code) {
  return switch (code) {
    'en' => _LanguageChoice(
      code: 'en',
      flag: '🇬🇧',
      mark: l10n.languageShortEn,
      label: l10n.englishLabel,
    ),
    'ar' => _LanguageChoice(
      code: 'ar',
      flag: '🇹🇳',
      mark: l10n.languageShortAr,
      label: l10n.arabicLabel,
    ),
    _ => _LanguageChoice(
      code: 'fr',
      flag: '🇫🇷',
      mark: l10n.languageShortFr,
      label: l10n.frenchLabel,
    ),
  };
}

class _Flag extends StatelessWidget {
  const _Flag(this.flag);

  final String flag;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Text(flag, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({required this.choice, required this.selected});

  final _LanguageChoice choice;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = Theme.of(context).textTheme.bodyLarge?.copyWith(
      color: selected ? colors.brass : colors.text,
      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
    );
    return Row(
      children: [
        _Flag(choice.flag),
        const SizedBox(width: AppSpace.sm),
        Expanded(child: Text(choice.label, style: style)),
        if (selected)
          Icon(Icons.check_rounded, color: colors.brass, size: AppType.title),
      ],
    );
  }
}
