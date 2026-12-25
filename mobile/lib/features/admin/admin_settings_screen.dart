import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:phone_input/phone_input_package.dart';

import '../../core/catalog/salon_services.dart';
import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/dio_client.dart';
import '../../core/models/salon.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/sb_refresh.dart';
import '../../core/widgets/logout_dialog.dart';
import '../../core/widgets/navigation_chrome.dart';
import '../../core/widgets/sb_button.dart';
import '../../core/widgets/sb_sheet.dart';
import '../../core/widgets/sb_card.dart';
import '../../core/widgets/sb_chip.dart';
import '../../core/widgets/sb_direction_icon.dart';
import '../../core/widgets/sb_phone_field.dart';
import '../../core/widgets/sb_text_field.dart';
import '../../core/widgets/sb_toast.dart';
import '../../core/widgets/service_thumb.dart';
import '../../core/widgets/shimmer.dart';
import '../../core/widgets/brand_logo.dart';
import '../auth/auth_controller.dart';
import '../client_booking/booking_repository.dart';
import '../client_booking/models.dart';
import '../client_booking/salon_hours.dart';
import '../client_booking/widgets/address_map_field.dart';
import '../employee/employee_shell.dart';
import '../staff/staff_actions.dart';
import 'admin_repository.dart';

class AdminSettingsScreen extends ConsumerWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final services = ref.watch(adminServicesProvider);
    final locations = ref.watch(adminLocationsProvider);
    final language = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: StaffAppBar(title: l10n.settingsTitle),
      body: StaffPage(
        child: SbRefresh(
          onRefresh: () async {
            final services = ref.refresh(adminServicesProvider.future);
            final locations = ref.refresh(adminLocationsProvider.future);
            await services;
            await locations;
          },
          child: ListView(
            physics: sbRefreshPhysics,
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpace.sm,
              AppSpace.sm,
              AppSpace.sm,
              AppSpace.lg,
            ),
            children: [
              _Heading(l10n.servicesAdmin),
              services.when(
                loading: () => const SettingsTileSkeleton(),
                error: (error, _) => ErrorView(
                  message: apiErrorText(l10n, error),
                  onRetry: () => ref.invalidate(adminServicesProvider),
                ),
                data: (catalog) => _ServiceSections(
                  items: catalog.services,
                  hidden: catalog.hiddenCategories,
                  language: language,
                  onEdit: (service) => _serviceSheet(context, ref, service),
                  onToggle: (service, value) =>
                      _toggleService(context, ref, service, value),
                  onDelete: (service) => _deleteService(context, ref, service),
                  onDeleteCategory: (category) =>
                      _deleteCategory(context, ref, category),
                  onAdd: () => _serviceSheet(context, ref, null),
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              _Heading(l10n.salonsAdmin),
              locations.when(
                loading: () => const SettingsTileSkeleton(),
                error: (error, _) => ErrorView(
                  message: apiErrorText(l10n, error),
                  onRetry: () => ref.invalidate(adminLocationsProvider),
                ),
                data: (items) => Column(
                  children: [
                    for (var i = 0; i < items.length; i += 1) ...[
                      _PlaceCard(
                        salon: items[i],
                        onTap: () => _salonSheet(context, ref, items[i]),
                      ),
                      if (i != items.length - 1)
                        const SizedBox(height: AppSpace.sm),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              _Heading(l10n.aboutTitle),
              SbCard(
                child: Row(
                  children: [
                    const BrandLogo(size: 72),
                    const SizedBox(width: AppSpace.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.appTitle,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppSpace.xs),
                          Text(
                            l10n.aboutBody,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          if (isDemoBuild) ...[
                            const SizedBox(height: AppSpace.xs),
                            Text(
                              l10n.demoVersionLabel,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: context.colors.brass),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.md),
              SbButton(
                label: l10n.openSettings,
                variant: SbButtonVariant.secondary,
                onPressed: () => context.push('/settings'),
              ),
              const SizedBox(height: AppSpace.sm),
              SbButton(
                label: l10n.logout,
                variant: SbButtonVariant.ghost,
                onPressed: () async {
                  final ok = await confirmLogout(context);
                  if (!ok || !context.mounted) return;
                  await ref.read(authControllerProvider.notifier).logout();
                  if (!context.mounted) return;
                  context.go('/');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _serviceSheet(
    BuildContext context,
    WidgetRef ref,
    ServiceOffer? service,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _ServiceEditor(service: service),
    );
  }

  Future<void> _toggleService(
    BuildContext context,
    WidgetRef ref,
    ServiceOffer service,
    bool active,
  ) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(adminRepositoryProvider).saveService({
        'name': service.name.toJson(),
        'description': service.description.toJson(),
        'category': service.category,
        'section': service.section,
        'sortOrder': service.sortOrder,
        'price': service.price,
        'priceFrom': service.priceFrom,
        'unit': service.unit,
        'image': service.image,
        'durationMin': service.durationMin,
        'isActive': active,
      }, id: service.id);
      buzz();
      ref.invalidate(adminServicesProvider);
    } on ApiException catch (error) {
      if (!context.mounted) return;
      showSbToast(context, apiErrorText(l10n, error), kind: SbToastKind.error);
    }
  }

  Future<void> _deleteService(
    BuildContext context,
    WidgetRef ref,
    ServiceOffer service,
  ) async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirmAction(context, title: l10n.confirmDelete);
    if (!ok || !context.mounted) return;
    try {
      await ref.read(adminRepositoryProvider).deleteService(service.id);
      buzz();
      ref.invalidate(adminServicesProvider);
    } on ApiException catch (error) {
      if (!context.mounted) return;
      showSbToast(context, apiErrorText(l10n, error), kind: SbToastKind.error);
    }
  }

  Future<void> _deleteCategory(
    BuildContext context,
    WidgetRef ref,
    String category,
  ) async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirmAction(
      context,
      title: l10n.deleteCategory(salonCategoryLabel(l10n, category)),
    );
    if (!ok || !context.mounted) return;
    try {
      await ref.read(adminRepositoryProvider).deleteCategory(category);
      buzz();
      ref.invalidate(adminServicesProvider);
    } on ApiException catch (error) {
      if (!context.mounted) return;
      showSbToast(context, apiErrorText(l10n, error), kind: SbToastKind.error);
    }
  }

  Future<void> _salonSheet(BuildContext context, WidgetRef ref, Salon salon) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _SalonEditor(salon: salon),
    );
  }
}

class _ServiceEditor extends ConsumerStatefulWidget {
  const _ServiceEditor({required this.service});

  final ServiceOffer? service;

  @override
  ConsumerState<_ServiceEditor> createState() => _ServiceEditorState();
}

class _ServiceEditorState extends ConsumerState<_ServiceEditor> {
  late final TextEditingController _fr = TextEditingController(
    text: widget.service?.name.fr ?? '',
  );
  late final TextEditingController _ar = TextEditingController(
    text: widget.service?.name.ar ?? '',
  );
  late final TextEditingController _en = TextEditingController(
    text: widget.service?.name.en ?? '',
  );
  late final TextEditingController _price = TextEditingController(
    text: widget.service == null ? '' : '${widget.service!.price}',
  );
  late final TextEditingController _duration = TextEditingController(
    text: widget.service == null ? '30' : '${widget.service!.durationMin}',
  );
  late final TextEditingController _descriptionFr = TextEditingController(
    text: widget.service?.description.fr ?? '',
  );
  late final TextEditingController _descriptionEn = TextEditingController(
    text: widget.service?.description.en ?? '',
  );
  late final TextEditingController _descriptionAr = TextEditingController(
    text: widget.service?.description.ar ?? '',
  );
  late String _category =
      salonServiceCategories.contains(widget.service?.category)
      ? widget.service!.category
      : salonServiceCategories.first;
  late String _section = widget.service?.section ?? '';
  late bool _priceFrom = widget.service?.priceFrom ?? false;
  late bool _perPiece = widget.service?.unit == 'piece';
  late bool _active = widget.service?.isActive ?? true;
  Uint8List? _photoBytes;
  String? _savedId;
  bool _saving = false;

  @override
  void dispose() {
    _fr.dispose();
    _ar.dispose();
    _en.dispose();
    _price.dispose();
    _duration.dispose();
    _descriptionFr.dispose();
    _descriptionEn.dispose();
    _descriptionAr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SbSheet(
      title: widget.service == null ? l10n.addService : l10n.editService,
      children: [
          LayoutBuilder(
            builder: (context, constraints) => ServiceThumb(
              image: widget.service?.image ?? '',
              category: _category,
              bytes: _photoBytes,
              size: 180,
              width: constraints.maxWidth,
              radius: AppRadius.card,
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          SbButton(
            label: l10n.serviceTakePhoto,
            variant: SbButtonVariant.secondary,
            onPressed: _saving ? null : _takePhoto,
          ),
          const SizedBox(height: AppSpace.sm),
          SbTextField(controller: _fr, label: l10n.nameFr),
          const SizedBox(height: AppSpace.sm),
          SbTextField(controller: _en, label: l10n.nameEn),
          const SizedBox(height: AppSpace.sm),
          SbTextField(controller: _ar, label: l10n.nameAr),
          const SizedBox(height: AppSpace.sm),
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              for (final category in salonServiceCategories.where(
                (category) =>
                    category == _category ||
                    !(ref
                            .watch(adminServicesProvider)
                            .asData
                            ?.value
                            .hiddenCategories
                            .contains(category) ??
                        false),
              ))
                SbChip(
                  label: salonCategoryLabel(l10n, category),
                  selected: _category == category,
                  onTap: () => setState(() {
                    _category = category;
                    if (!salonSectionsFor(category).contains(_section)) {
                      _section = '';
                    }
                  }),
                ),
            ],
          ),
          if (salonSectionsFor(_category).isNotEmpty) ...[
            const SizedBox(height: AppSpace.sm),
            Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.sm,
              children: [
                for (final section in salonSectionsFor(_category))
                  SbChip(
                    label: salonSectionLabel(l10n, section),
                    selected: _section == section,
                    onTap: () => setState(() => _section = section),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpace.sm),
          SbTextField(
            controller: _descriptionFr,
            label: l10n.descriptionFr,
            maxLines: 2,
          ),
          const SizedBox(height: AppSpace.sm),
          SbTextField(
            controller: _descriptionEn,
            label: l10n.descriptionEn,
            maxLines: 2,
          ),
          const SizedBox(height: AppSpace.sm),
          SbTextField(
            controller: _descriptionAr,
            label: l10n.descriptionAr,
            maxLines: 2,
          ),
          const SizedBox(height: AppSpace.sm),
          SbTextField(
            controller: _price,
            label: l10n.priceLabel,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: AppSpace.sm),
          SbTextField(
            controller: _duration,
            label: l10n.durationLabel,
            keyboardType: TextInputType.number,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.priceFromLabel),
            value: _priceFrom,
            onChanged: (value) => setState(() => _priceFrom = value),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.pricePerPieceLabel),
            value: _perPiece,
            onChanged: (value) => setState(() => _perPiece = value),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.activeLabel),
            value: _active,
            onChanged: (value) => setState(() => _active = value),
          ),
          const SizedBox(height: AppSpace.sm),
          SbButton(label: l10n.save, onPressed: _saving ? null : _save),
          if (widget.service != null) ...[
            const SizedBox(height: AppSpace.sm),
            SbButton(
              label: l10n.delete,
              variant: SbButtonVariant.secondary,
              onPressed: _delete,
            ),
          ],
      ],
    );
  }

  Map<String, dynamic>? _body() {
    final price = num.tryParse(_price.text.trim());
    final duration = int.tryParse(_duration.text.trim());
    final en = _en.text.trim();
    if (_fr.text.trim().length < 2 ||
        _ar.text.trim().length < 2 ||
        (en.isNotEmpty && en.length < 2) ||
        price == null ||
        duration == null) {
      return null;
    }
    return {
      'name': {
        'fr': _fr.text.trim(),
        'ar': _ar.text.trim(),
        if (en.length >= 2) 'en': en,
      },
      'description': {
        'fr': _descriptionFr.text.trim(),
        'en': _descriptionEn.text.trim(),
        'ar': _descriptionAr.text.trim(),
      },
      'category': _category,
      'section': salonSectionsFor(_category).contains(_section) ? _section : '',
      'sortOrder': widget.service?.sortOrder ?? 0,
      'price': price,
      'priceFrom': _priceFrom,
      'unit': _perPiece ? 'piece' : '',
      'image': widget.service?.image ?? '',
      'durationMin': duration,
      'isActive': _active,
    };
  }

  Future<void> _takePhoto() async {
    try {
      final shot = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );
      if (shot == null || !mounted) return;
      final bytes = await shot.readAsBytes();
      if (bytes.isEmpty || !mounted) return;
      setState(() => _photoBytes = bytes);
    } on PlatformException {
      if (!mounted) return;
      showSbToast(
        context,
        AppLocalizations.of(context).chatCameraDenied,
        kind: SbToastKind.error,
      );
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final body = _body();
    if (body == null) {
      showSbToast(context, l10n.errorValidation, kind: SbToastKind.warning);
      return;
    }
    setState(() => _saving = true);
    try {
      final repo = ref.read(adminRepositoryProvider);
      final saved = await repo.saveService(
        body,
        id: _savedId ?? widget.service?.id,
      );
      _savedId = saved.id;
      if (_photoBytes != null) {
        await repo.uploadServicePhoto(saved.id, _photoBytes!);
      }
      buzz();
      ref.invalidate(adminServicesProvider);
      ref.invalidate(servicesProvider);
      if (!mounted) return;
      Navigator.pop(context);
    } on ApiException catch (error) {
      if (!mounted) return;
      showSbToast(context, apiErrorText(l10n, error), kind: SbToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final service = widget.service;
    if (service == null) return;
    final l10n = AppLocalizations.of(context);
    final ok = await confirmAction(context, title: l10n.confirmDelete);
    if (!ok || !mounted) return;
    try {
      await ref.read(adminRepositoryProvider).deleteService(service.id);
      buzz();
      ref.invalidate(adminServicesProvider);
      if (!mounted) return;
      Navigator.pop(context);
    } on ApiException catch (error) {
      if (!mounted) return;
      showSbToast(context, apiErrorText(l10n, error), kind: SbToastKind.error);
    }
  }
}

class _SalonEditor extends ConsumerStatefulWidget {
  const _SalonEditor({required this.salon});

  final Salon salon;

  @override
  ConsumerState<_SalonEditor> createState() => _SalonEditorState();
}

class _SalonEditorState extends ConsumerState<_SalonEditor> {
  late final TextEditingController _name = TextEditingController(
    text: widget.salon.name,
  );
  late final TextEditingController _address = TextEditingController(
    text: widget.salon.address,
  );
  late final TextEditingController _map = TextEditingController(
    text: widget.salon.mapLink,
  );
  late final TextEditingController _facebook = TextEditingController(
    text: widget.salon.facebook,
  );
  late final TextEditingController _instagram = TextEditingController(
    text: widget.salon.instagram,
  );
  late final TextEditingController _tiktok = TextEditingController(
    text: widget.salon.tiktok,
  );
  late final PhoneController _phone = PhoneController(
    phoneNumberFrom(widget.salon.phone),
  );
  late final PhoneController _whatsapp = PhoneController(
    phoneNumberFrom(widget.salon.whatsapp),
  );
  late List<OpeningHour> _hours = _editableHours(widget.salon.openingHours);

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _map.dispose();
    _facebook.dispose();
    _instagram.dispose();
    _tiktok.dispose();
    _phone.dispose();
    _whatsapp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final sorted = [..._hours]..sort((a, b) => a.day.compareTo(b.day));
    return SbSheet(
      title: l10n.editSalon,
      children: [
          SbTextField(controller: _name, label: l10n.fullNameLabel),
          const SizedBox(height: AppSpace.sm),
          AddressMapField(address: _address, mapLink: _map),
          const SizedBox(height: AppSpace.sm),
          SbPhoneField(controller: _phone, label: l10n.phoneLabel),
          const SizedBox(height: AppSpace.sm),
          SbPhoneField(controller: _whatsapp, label: l10n.whatsappLabel),
          const SizedBox(height: AppSpace.sm),
          SbTextField(controller: _facebook, label: l10n.facebookLabel),
          const SizedBox(height: AppSpace.sm),
          SbTextField(controller: _instagram, label: l10n.instagramLabel),
          const SizedBox(height: AppSpace.sm),
          SbTextField(controller: _tiktok, label: l10n.tiktokLabel),
          const SizedBox(height: AppSpace.md),
          Text(
            l10n.openingHours,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          for (final hour in sorted) ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_weekdayName(language, hour.day)),
              subtitle: hour.closed ? Text(l10n.closedDay) : null,
              value: !hour.closed,
              onChanged: (open) => _setHour(hour.day, closed: !open),
            ),
            if (!hour.closed) ...[
              Row(
                children: [
                  Expanded(
                    child: _HourButton(
                      caption: l10n.hoursFrom,
                      value: hour.open,
                      invalid: !_hoursInOrder(hour),
                      onPick: () => _pickHour(hour, start: true),
                    ),
                  ),
                  const SizedBox(width: AppSpace.xs),
                  Expanded(
                    child: _HourButton(
                      caption: l10n.hoursTo,
                      value: hour.close,
                      invalid: !_hoursInOrder(hour),
                      onPick: () => _pickHour(hour, start: false),
                    ),
                  ),
                ],
              ),
              if (!_hoursInOrder(hour)) ...[
                const SizedBox(height: AppSpace.xs),
                Text(
                  l10n.rangeOrder,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: context.colors.clay),
                ),
              ],
            ],
          ],
          const SizedBox(height: AppSpace.sm),
          SbButton(label: l10n.save, onPressed: _save),
      ],
    );
  }

  void _setHour(int day, {String? open, String? close, bool? closed}) {
    setState(() {
      _hours = [
        for (final item in _hours)
          if (item.day == day)
            OpeningHour(
              day: day,
              open: open ?? item.open,
              close: close ?? item.close,
              closed: closed ?? item.closed,
            )
          else
            item,
      ];
    });
  }

  Future<void> _pickHour(OpeningHour hour, {required bool start}) async {
    final current = start ? hour.open : hour.close;
    final parts = current.split(':');
    final picked = await showTimePicker(
      context: context,
      initialEntryMode: TimePickerEntryMode.input,
      initialTime: TimeOfDay(
        hour: int.tryParse(parts.first) ?? 9,
        minute: int.tryParse(parts.length > 1 ? parts[1] : '') ?? 0,
      ),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked == null) return;
    final value =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    _setHour(hour.day, open: start ? value : null, close: start ? null : value);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (_hours.any((hour) => !hour.closed && !_hoursInOrder(hour))) {
      showSbToast(context, l10n.rangeOrder, kind: SbToastKind.warning);
      return;
    }
    final phone = tunisiaPhone(_phone.value);
    final whatsappRaw = _whatsapp.value;
    final whatsapp = whatsappRaw == null || whatsappRaw.nsn.isEmpty
        ? ''
        : tunisiaPhone(whatsappRaw);
    final mapLink = _map.text.trim();
    if (phone == null ||
        whatsapp == null ||
        (mapLink.isNotEmpty && !validMapLink(mapLink))) {
      showSbToast(
        context,
        mapLink.isNotEmpty && !validMapLink(mapLink)
            ? l10n.mapLinkInvalid
            : l10n.phoneInvalid,
        kind: SbToastKind.warning,
      );
      return;
    }
    try {
      await ref.read(adminRepositoryProvider).updateLocation(widget.salon.id, {
        'name': _name.text.trim(),
        'address': _address.text.trim(),
        'city': widget.salon.city,
        'phone': phone,
        'whatsapp': whatsapp,
        'mapLink': mapLink,
        'facebook': _facebook.text.trim(),
        'instagram': _instagram.text.trim(),
        'tiktok': _tiktok.text.trim(),
        'openingHours': [
          for (final hour in _hours)
            {
              'day': hour.day,
              'open': hour.open,
              'close': hour.close,
              'closed': hour.closed,
            },
        ],
      });
      buzz();
      ref.invalidate(adminLocationsProvider);
      if (!mounted) return;
      Navigator.pop(context);
    } on ApiException catch (error) {
      if (!mounted) return;
      showSbToast(context, apiErrorText(l10n, error), kind: SbToastKind.error);
    }
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpace.sm),
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class _ServiceSections extends StatefulWidget {
  const _ServiceSections({
    required this.items,
    required this.hidden,
    required this.language,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
    required this.onDeleteCategory,
    required this.onAdd,
  });

  final List<ServiceOffer> items;
  final Set<String> hidden;
  final String language;
  final ValueChanged<ServiceOffer> onEdit;
  final void Function(ServiceOffer service, bool value) onToggle;
  final ValueChanged<ServiceOffer> onDelete;
  final ValueChanged<String> onDeleteCategory;
  final VoidCallback onAdd;

  @override
  State<_ServiceSections> createState() => _ServiceSectionsState();
}

class _ServiceSectionsState extends State<_ServiceSections> {
  String? _open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const order = salonServiceCategories;
    return Column(
      children: [
        for (final category in order.where(
          (category) => !widget.hidden.contains(category),
        )) ...[
          _CategoryCard(
            icon: salonCategoryIcon(category),
            label: salonCategoryLabel(l10n, category),
            open: _open == category,
            services: [
              for (final service in widget.items)
                if (service.category == category) service,
            ]..sort(
              (a, b) => compareSalonServices(
                section: a.section,
                sortOrder: a.sortOrder,
                name: a.name.forLanguage(widget.language),
                otherSection: b.section,
                otherSortOrder: b.sortOrder,
                otherName: b.name.forLanguage(widget.language),
              ),
            ),
            language: widget.language,
            onTap: () => setState(() {
              _open = _open == category ? null : category;
            }),
            onEdit: widget.onEdit,
            onToggle: widget.onToggle,
            onDelete: widget.onDelete,
            onDeleteCategory: () => widget.onDeleteCategory(category),
          ),
          const SizedBox(height: AppSpace.sm),
        ],
        SbButton(label: l10n.addService, onPressed: widget.onAdd),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.icon,
    required this.label,
    required this.open,
    required this.services,
    required this.language,
    required this.onTap,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
    required this.onDeleteCategory,
  });

  final IconData icon;
  final String label;
  final bool open;
  final List<ServiceOffer> services;
  final String language;
  final VoidCallback onTap;
  final ValueChanged<ServiceOffer> onEdit;
  final void Function(ServiceOffer service, bool value) onToggle;
  final ValueChanged<ServiceOffer> onDelete;
  final VoidCallback onDeleteCategory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Column(
      children: [
        SbCard(
          onTap: onTap,
          semanticLabel: label,
          child: Row(
            children: [
              _Badge(icon: icon, tint: colors.brass),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Text(
                '${services.length}',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: colors.brass),
              ),
              IconButton(
                tooltip: l10n.delete,
                onPressed: onDeleteCategory,
                icon: Icon(Icons.delete_outline_rounded, color: colors.clay),
                constraints: const BoxConstraints(
                  minWidth: AppLayout.minTarget,
                  minHeight: AppLayout.minTarget,
                ),
              ),
              Icon(
                open
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                color: colors.brass,
              ),
            ],
          ),
        ),
        if (open)
          for (final service in services) ...[
            const SizedBox(height: AppSpace.xs),
            _OfferCard(
              service: service,
              language: language,
              onTap: () => onEdit(service),
              onToggle: (value) => onToggle(service, value),
              onDelete: () => onDelete(service),
            ),
          ],
      ],
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({
    required this.service,
    required this.language,
    required this.onTap,
    required this.onToggle,
    required this.onDelete,
  });

  final ServiceOffer service;
  final String language;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final tint = service.isActive ? colors.moss : colors.clay;
    return SbCard(
      onTap: onTap,
      child: Row(
        children: [
          service.image.trim().isEmpty
              ? _Badge(icon: salonCategoryIcon(service.category), tint: tint)
              : ServiceThumb(
                  image: service.image,
                  category: service.category,
                  size: 64,
                ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name.forLanguage(language),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  '${servicePriceLabel(l10n, service)} · ${l10n.durationMinutes(service.durationMin)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (service.description.forLanguage(language).trim().isNotEmpty)
                  Text(
                    service.description.forLanguage(language),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: onDelete,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: colors.clay,
                      size: 18,
                    ),
                    label: Text(l10n.delete),
                    style: TextButton.styleFrom(
                      foregroundColor: colors.clay,
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpace.xs,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.editService,
            onPressed: onTap,
            icon: Icon(Icons.edit_rounded, color: colors.brass),
            constraints: const BoxConstraints(
              minWidth: AppLayout.minTarget,
              minHeight: AppLayout.minTarget,
            ),
          ),
          Switch(value: service.isActive, onChanged: onToggle),
        ],
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.salon, required this.onTap});

  final Salon salon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final today = hoursToday(salon);
    final open = today != null && !today.closed;
    return SbCard(
      onTap: onTap,
      child: Row(
        children: [
          _Badge(icon: Icons.storefront_rounded, tint: colors.brass),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  salon.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  '${salon.address}, ${salon.city}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  open ? l10n.openNow : l10n.closedNow,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: open ? colors.moss : colors.clay,
                  ),
                ),
                if (open)
                  Text(
                    '${today.open}–${today.close}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          SbDirectionIcon(color: colors.text, size: AppType.title),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.tint});

  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppLayout.minTarget,
      height: AppLayout.minTarget,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Icon(icon, color: tint, size: AppType.title),
    );
  }
}

List<OpeningHour> _editableHours(List<OpeningHour> source) {
  return [for (var day = 0; day < 7; day += 1) _hourOrDefault(source, day)];
}

OpeningHour _hourOrDefault(List<OpeningHour> source, int day) {
  for (final hour in source) {
    if (hour.day != day) continue;
    return OpeningHour(
      day: day,
      open: hour.open.isEmpty ? '09:00' : hour.open,
      close: hour.close.isEmpty ? '19:00' : hour.close,
      closed: hour.closed,
    );
  }
  return OpeningHour(day: day, open: '09:00', close: '19:00', closed: true);
}

bool _hoursInOrder(OpeningHour hour) {
  if (hour.close == '00:00') return hour.open != '00:00';
  return hour.open.compareTo(hour.close) < 0;
}

class _HourButton extends StatelessWidget {
  const _HourButton({
    required this.caption,
    required this.value,
    required this.invalid,
    required this.onPick,
  });

  final String caption;
  final String value;
  final bool invalid;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.control);
    return Semantics(
      button: true,
      label: '$caption $value',
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: invalid ? colors.clay : colors.brass),
        ),
        child: InkWell(
          onTap: onPick,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppLayout.minTarget),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpace.sm,
                vertical: AppSpace.xs,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    color: invalid ? colors.clay : colors.brass,
                    size: AppType.title,
                  ),
                  const SizedBox(width: AppSpace.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          value,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _weekdayName(String language, int day) {
  return DateFormat.EEEE(
    language,
  ).format(DateTime(2023, 1, 1).add(Duration(days: day)));
}
