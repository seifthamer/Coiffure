import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phone_input/phone_input_package.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/tunis_time.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/sb_button.dart';
import '../../core/widgets/sb_chip.dart';
import '../../core/widgets/sb_phone_field.dart';
import '../../core/widgets/sb_sheet.dart';
import '../../core/widgets/sb_text_field.dart';
import '../../core/widgets/sb_toast.dart';
import '../../core/widgets/shimmer.dart';
import '../client_booking/booking_format.dart';
import '../client_booking/booking_repository.dart';
import '../client_booking/models.dart';
import '../client_booking/widgets/time_chip.dart';
import '../staff/staff_actions.dart';
import 'admin_repository.dart';

Future<void> showAdminBookingSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const _AdminBookingSheet(),
  );
}

class _AdminBookingSheet extends ConsumerStatefulWidget {
  const _AdminBookingSheet();

  @override
  ConsumerState<_AdminBookingSheet> createState() => _AdminBookingSheetState();
}

class _AdminBookingSheetState extends ConsumerState<_AdminBookingSheet> {
  String? _locationId;
  String? _employeeId;
  final List<String> _services = [];
  DateTime _date = tunisToday();
  String? _time;
  final _search = TextEditingController();
  final _name = TextEditingController();
  final _phone = PhoneController(null);
  var _saving = false;
  String? _error;

  @override
  void dispose() {
    _search.dispose();
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final salons = ref.watch(adminLocationsProvider);
    final team = ref.watch(teamProvider('active'));
    final services = ref.watch(servicesProvider);
    final clients = ref.watch(clientsProvider);
    final date = isoDate(_date);
    return SbSheet(
      title: l10n.adminBookForClient,
      hint: l10n.adminBookForClientHint,
      children: [
        salons.when(
          loading: () => const SettingsTileSkeleton(),
          error: (error, _) => _ErrorText(apiErrorText(l10n, error)),
          data: (items) {
            _locationId ??= items.isEmpty ? null : items.first.id;
            if (items.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionLabel(l10n.stepSalon),
                Wrap(
                  spacing: AppSpace.xs,
                  runSpacing: AppSpace.xs,
                  children: [
                    for (final salon in items)
                      SbChip(
                        label: salon.name,
                        selected: salon.id == _locationId,
                        onTap: () => setState(() {
                          _locationId = salon.id;
                          _employeeId = null;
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
        _SectionLabel(l10n.stepBarber),
        team.when(
          loading: () => const SettingsTileSkeleton(),
          error: (error, _) => _ErrorText(apiErrorText(l10n, error)),
          data: (people) {
            final here = people
                .where((person) => person.locationIds.contains(_locationId))
                .toList();
            if (_employeeId != null &&
                !here.any((person) => person.id == _employeeId)) {
              _employeeId = null;
            }
            _employeeId ??= here.isEmpty ? null : here.first.id;
            if (here.isEmpty) {
              return Text(
                l10n.noEmployeeHere,
                style: Theme.of(context).textTheme.bodyMedium,
              );
            }
            return Wrap(
              spacing: AppSpace.xs,
              runSpacing: AppSpace.xs,
              children: [
                for (final person in here)
                  SbChip(
                    label: person.fullName,
                    selected: person.id == _employeeId,
                    onTap: () => setState(() {
                      _employeeId = person.id;
                      _time = null;
                    }),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpace.md),
        _SectionLabel(l10n.stepServices),
        services.when(
          loading: () => const SettingsTileSkeleton(),
          error: (error, _) => _ErrorText(apiErrorText(l10n, error)),
          data: (items) => _ServicePicker(
            items: items,
            language: language,
            selected: _services,
            onToggle: (id) => setState(() {
              if (_services.contains(id)) {
                _services.remove(id);
              } else {
                _services.add(id);
              }
              _time = null;
            }),
          ),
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
              lastDate: today.add(const Duration(days: 60)),
            );
            if (picked == null) return;
            setState(() {
              _date = DateTime(picked.year, picked.month, picked.day);
              _time = null;
            });
          },
        ),
        if (_locationId != null &&
            _employeeId != null &&
            _services.isNotEmpty) ...[
          const SizedBox(height: AppSpace.md),
          _SectionLabel(l10n.timeLabel),
          _Slots(
            locationId: _locationId!,
            employeeId: _employeeId!,
            serviceIds: List<String>.from(_services),
            date: date,
            selected: _time,
            onPick: (value) => setState(() => _time = value),
          ),
        ],
        const SizedBox(height: AppSpace.md),
        _SectionLabel(l10n.clientLabel),
        SbTextField(
          controller: _search,
          label: l10n.adminClientSearch,
          textInputAction: TextInputAction.next,
          onChanged: (_) => setState(() {}),
        ),
        clients.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
          data: (rows) {
            final query = _search.text.trim().toLowerCase();
            if (query.length < 2) return const SizedBox.shrink();
            final matches = rows
                .where((client) {
                  final name = client.fullName.toLowerCase();
                  final phone = client.phone.toLowerCase();
                  return name.contains(query) || phone.contains(query);
                })
                .take(8)
                .toList();
            if (matches.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsetsDirectional.only(top: AppSpace.xs),
              child: Wrap(
                spacing: AppSpace.xs,
                runSpacing: AppSpace.xs,
                children: [
                  for (final client in matches)
                    SbChip(
                      label: client.fullName,
                      selected: _name.text.trim() == client.fullName &&
                          _samePhone(client.phone),
                      onTap: () {
                        _name.text = client.fullName;
                        _phone.value = phoneNumberFrom(client.phone);
                        setState(() => _error = null);
                      },
                    ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: AppSpace.sm),
        SbTextField(
          controller: _name,
          label: l10n.fullNameLabel,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpace.sm),
        SbPhoneField(controller: _phone, label: l10n.phoneLabel),
        if (_error != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: AppSpace.sm),
            child: _ErrorText(_error!),
          ),
        const SizedBox(height: AppSpace.md),
        SbButton(
          label: l10n.adminBookSave,
          loading: _saving,
          onPressed: _saving ? null : _save,
        ),
      ],
    );
  }

  bool _samePhone(String stored) {
    final current = tunisiaPhone(_phone.value);
    if (current == null) return false;
    String digits(String value) => value.replaceAll(RegExp(r'\D'), '');
    return digits(current) == digits(stored);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final phone = tunisiaPhone(_phone.value);
    if (_name.text.trim().length < 2 ||
        phone == null ||
        _locationId == null ||
        _employeeId == null ||
        _services.isEmpty ||
        _time == null) {
      setState(() => _error = l10n.errorValidation);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(adminRepositoryProvider).createBooking(
        locationId: _locationId!,
        employeeId: _employeeId!,
        serviceIds: List<String>.from(_services),
        date: isoDate(_date),
        startTime: _time!,
        name: _name.text.trim(),
        phone: phone,
      );
      buzz();
      ref.invalidate(adminBookingsProvider);
      ref.invalidate(clientsProvider);
      if (!mounted) return;
      Navigator.pop(context);
      showSbToast(context, l10n.adminBookCreated);
    } on ApiException catch (error) {
      setState(() => _error = apiErrorText(l10n, error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class _ServicePicker extends StatelessWidget {
  const _ServicePicker({
    required this.items,
    required this.language,
    required this.selected,
    required this.onToggle,
  });

  final List<ServiceOffer> items;
  final String language;
  final List<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chosen = items.where((service) => selected.contains(service.id));
    final price = chosen.fold<num>(0, (sum, service) => sum + service.price);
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
                selected: selected.contains(service.id),
                onTap: () => onToggle(service.id),
              ),
          ],
        ),
        if (chosen.isNotEmpty) ...[
          const SizedBox(height: AppSpace.xs),
          Text(
            '${money(l10n, price)} · ${l10n.durationMinutes(minutes)}',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: context.colors.brass),
          ),
        ],
      ],
    );
  }
}

class _Slots extends ConsumerWidget {
  const _Slots({
    required this.locationId,
    required this.employeeId,
    required this.serviceIds,
    required this.date,
    required this.selected,
    required this.onPick,
  });

  final String locationId;
  final String employeeId;
  final List<String> serviceIds;
  final String date;
  final String? selected;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final query = SlotQuery(
      locationId: locationId,
      employeeId: employeeId,
      date: date,
      serviceIds: serviceIds,
    );
    final slots = ref.watch(slotsProvider(query));
    return slots.when(
      loading: () => const TimeChipGridSkeleton(),
      error: (error, _) => _ErrorText(apiErrorText(l10n, error)),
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

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(color: context.colors.clay),
    );
  }
}
