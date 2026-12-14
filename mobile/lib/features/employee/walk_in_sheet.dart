import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phone_input/phone_input_package.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/models/salon.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/tunis_time.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/sb_button.dart';
import '../../core/widgets/sb_sheet.dart';
import '../../core/widgets/sb_chip.dart';
import '../../core/widgets/sb_phone_field.dart';
import '../../core/widgets/sb_text_field.dart';
import '../../core/widgets/shimmer.dart';
import '../auth/auth_controller.dart';
import '../auth/auth_repository.dart';
import '../client_booking/booking_format.dart';
import '../client_booking/booking_repository.dart';
import '../client_booking/widgets/time_chip.dart';
import '../staff/staff_actions.dart';
import 'employee_repository.dart';

Future<void> showWalkInSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const _WalkInSheet(),
  );
}

class _WalkInSheet extends ConsumerStatefulWidget {
  const _WalkInSheet();

  @override
  ConsumerState<_WalkInSheet> createState() => _WalkInSheetState();
}

class _WalkInSheetState extends ConsumerState<_WalkInSheet> {
  String? _locationId;
  final List<String> _services = [];
  DateTime _date = tunisToday();
  String? _time;
  final _name = TextEditingController();
  final _phone = PhoneController(null);
  var _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final user = ref.watch(authControllerProvider).user;
    final salons = ref.watch(salonsProvider);
    final services = ref.watch(servicesProvider);
    final date = isoDate(_date);
    return SbSheet(
      title: l10n.walkIn,
      hint: l10n.walkInHint,
      children: [
            salons.when(
              loading: () => const SettingsTileSkeleton(),
              error: (error, _) => Text(
                apiErrorText(l10n, error),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: context.colors.clay,
                ),
              ),
              data: (items) {
                final mine = _mine(items, user?.locationIds ?? const []);
                _locationId ??= mine.isEmpty ? null : mine.first.id;
                if (mine.length < 2) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionLabel(l10n.stepSalon),
                    Wrap(
                      spacing: AppSpace.xs,
                      runSpacing: AppSpace.xs,
                      children: [
                        for (final salon in mine)
                          SbChip(
                            label: salon.name,
                            selected: salon.id == _locationId,
                            onTap: () => setState(() {
                              _locationId = salon.id;
                              _time = null;
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.md),
                  ],
                );
              },
            ),
            _SectionLabel(l10n.stepServices),
            services.when(
              loading: () => const SettingsTileSkeleton(),
              error: (error, _) => Text(
                apiErrorText(l10n, error),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: context.colors.clay,
                ),
              ),
              data: (items) {
                final chosen = items
                    .where((service) => _services.contains(service.id))
                    .toList();
                final price = chosen.fold<num>(
                  0,
                  (sum, service) => sum + service.price,
                );
                final minutes = chosen.fold<int>(
                  0,
                  (sum, service) => sum + service.durationMin,
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpace.xs,
                      runSpacing: AppSpace.xs,
                      children: [
                        for (final service in items)
                          SbChip(
                            label:
                                '${service.name.forLanguage(language)} · ${money(l10n, service.price)}',
                            selected: _services.contains(service.id),
                            onTap: () => setState(() {
                              if (_services.contains(service.id)) {
                                _services.remove(service.id);
                              } else {
                                _services.add(service.id);
                              }
                              _time = null;
                            }),
                          ),
                      ],
                    ),
                    if (chosen.isNotEmpty) ...[
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        '${money(l10n, price)} · ${l10n.durationMinutes(minutes)}',
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(color: context.colors.brass),
                      ),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpace.md),
            _SectionLabel(l10n.dateLabel),
            _DateButton(
              label: formatIsoDate(date, language),
              onPick: () async {
                final today = tunisToday();
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: today,
                  lastDate: today.add(const Duration(days: 30)),
                );
                if (picked == null) return;
                setState(() {
                  _date = DateTime(picked.year, picked.month, picked.day);
                  _time = null;
                });
              },
            ),
            if (_locationId != null && _services.isNotEmpty) ...[
              const SizedBox(height: AppSpace.md),
              _SectionLabel(l10n.timeLabel),
              _Slots(
                locationId: _locationId!,
                serviceIds: List<String>.from(_services),
                date: date,
                selected: _time,
                onPick: (value) => setState(() => _time = value),
              ),
            ],
            const SizedBox(height: AppSpace.md),
            _SectionLabel(l10n.clientLabel),
            SbTextField(
              controller: _name,
              label: l10n.fullNameLabel,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpace.sm),
            SbPhoneField(controller: _phone, label: l10n.optionalPhone),
            if (_error != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: AppSpace.sm),
                child: Text(
                  _error!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.colors.clay,
                  ),
                ),
              ),
            const SizedBox(height: AppSpace.md),
            SbButton(
              label: l10n.walkInSave,
              loading: _saving,
              onPressed: _saving ? null : _save,
            ),
      ],
    );
  }

  List<Salon> _mine(List<Salon> salons, List<String> ids) {
    if (ids.isEmpty) return salons;
    final mine = salons.where((salon) => ids.contains(salon.id)).toList();
    return mine.isEmpty ? salons : mine;
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final entered = _phone.value?.nsn.isNotEmpty ?? false;
    final phone = tunisiaPhone(_phone.value);
    if (_name.text.trim().length < 2 ||
        _locationId == null ||
        _services.isEmpty ||
        _time == null ||
        (entered && phone == null)) {
      setState(() => _error = l10n.errorValidation);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(employeeRepositoryProvider)
          .walkIn(
            locationId: _locationId!,
            serviceIds: List<String>.from(_services),
            date: isoDate(_date),
            startTime: _time!,
            name: _name.text.trim(),
            phone: phone,
          );
      buzz();
      ref.invalidate(myBookingsProvider);
      if (!mounted) return;
      Navigator.pop(context);
    } on ApiException catch (error) {
      setState(() => _error = apiErrorText(l10n, error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpace.xs),
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({required this.label, required this.onPick});

  final String label;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.control);
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: colors.brass, width: 1.5),
      ),
      child: InkWell(
        onTap: onPick,
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppLayout.buttonHeight),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpace.sm,
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_month_rounded, color: colors.brass),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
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

class _Slots extends ConsumerWidget {
  const _Slots({
    required this.locationId,
    required this.serviceIds,
    required this.date,
    required this.selected,
    required this.onPick,
  });

  final String locationId;
  final List<String> serviceIds;
  final String date;
  final String? selected;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authControllerProvider).user;
    if (user == null) return const SizedBox.shrink();
    final query = SlotQuery(
      locationId: locationId,
      employeeId: user.id,
      date: date,
      serviceIds: serviceIds,
    );
    final slots = ref.watch(slotsProvider(query));
    return slots.when(
      loading: () => const TimeChipGridSkeleton(),
      error: (error, _) => Text(
        apiErrorText(l10n, error),
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: context.colors.clay),
      ),
      data: (times) {
        if (times.isEmpty) {
          return EmptyState(
            title: l10n.noSlotsTitle,
            body: l10n.noSlotsBody,
            icon: Icons.schedule_rounded,
          );
        }
        return Wrap(
          spacing: AppSpace.xs,
          runSpacing: AppSpace.xs,
          children: [
            for (final time in times)
              TimeChip(
                time: time,
                selected: time == selected,
                onTap: () => onPick(time),
              ),
          ],
        );
      },
    );
  }
}
