import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phone_input/phone_input_package.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/tunis_time.dart';
import '../../core/widgets/sb_button.dart';
import '../../core/widgets/sb_card.dart';
import '../../core/widgets/sb_phone_field.dart';
import '../../core/widgets/sb_text_field.dart';
import 'cancel_booking.dart';
import 'booking_format.dart';
import 'booking_repository.dart';
import 'last_booking.dart';
import 'models.dart';
import 'phone.dart';

class LookupScreen extends ConsumerStatefulWidget {
  const LookupScreen({this.initialCode, this.initialPhone, super.key});

  final String? initialCode;
  final String? initialPhone;

  @override
  ConsumerState<LookupScreen> createState() => _LookupScreenState();
}

class _LookupScreenState extends ConsumerState<LookupScreen> {
  late final TextEditingController _code;
  late final PhoneController _phone;
  ClientBooking? _booking;
  String? _error;
  var _loading = false;
  var _phoneError = false;
  var _started = false;

  @override
  void initState() {
    super.initState();
    _code = TextEditingController(text: widget.initialCode ?? '');
    _phone = PhoneController(phoneNumberFrom(widget.initialPhone));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final phone = canonicalPhone(widget.initialPhone ?? '');
      if ((widget.initialCode ?? '').trim().length == 6 && phone != null) {
        _search();
      }
    });
  }

  @override
  void dispose() {
    _code.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final l10n = AppLocalizations.of(context);
    final phone = tunisiaPhone(_phone.value);
    final code = _code.text.trim().toUpperCase();
    if (phone == null || code.length != 6) {
      setState(() {
        _phoneError = phone == null;
        _booking = null;
        _loading = false;
        _error = code.length == 6 ? null : l10n.errorValidation;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _phoneError = false;
    });
    try {
      final booking = await ref
          .read(bookingRepositoryProvider)
          .lookup(code: code, phone: phone);
      if (!mounted) return;
      setState(() {
        _booking = booking;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _booking = null;
        _loading = false;
        _error = error.code == 'NOT_FOUND'
            ? l10n.bookingNotFound
            : apiErrorText(l10n, error);
      });
    }
  }

  Future<void> _cancel() async {
    final booking = _booking;
    final phone = tunisiaPhone(_phone.value);
    if (booking == null || phone == null) return;
    final confirmed = await askToCancelBooking(context);
    if (!confirmed || !mounted) return;
    setState(() => _loading = true);
    try {
      final updated = await ref
          .read(bookingRepositoryProvider)
          .cancel(code: booking.code, phone: phone);
      final saved = ref.read(lastBookingProvider);
      if (saved?.code == updated.code) {
        await ref.read(lastBookingProvider.notifier).remember(updated);
      }
      if (!mounted) return;
      setState(() {
        _booking = updated;
        _loading = false;
        _error = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = apiErrorText(AppLocalizations.of(context), error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final booking = _booking;
    final start = booking == null ? null : DateTime.tryParse(booking.startAt);
    final allowed =
        booking != null &&
        booking.status == 'confirmed' &&
        start != null &&
        canCancelAt(start, DateTime.now());
    return Scaffold(
      appBar: AppBar(title: Text(l10n.myBooking)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppLayout.contentMax),
          child: ListView(
            padding: const EdgeInsetsDirectional.all(AppSpace.sm),
            children: [
              SbTextField(
                controller: _code,
                label: l10n.bookingCodeLabel,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpace.sm),
              SbPhoneField(
                controller: _phone,
                label: l10n.phoneLabel,
                hint: l10n.phoneHint,
                errorText: _phoneError ? l10n.phoneInvalid : null,
              ),
              const SizedBox(height: AppSpace.sm),
              SbButton(
                label: l10n.findBooking,
                loading: _loading,
                onPressed: _loading ? null : _search,
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpace.sm),
                Text(
                  _error!,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: context.colors.clay),
                ),
              ],
              if (booking != null) ...[
                const SizedBox(height: AppSpace.md),
                SbCard(
                  razorCut: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.code,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      Text(
                        statusLabel(l10n, booking.status),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        booking.location.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        booking.employeeName,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      Text(
                        '${formatIsoDate(booking.date, language)} · ${booking.startTime}–${booking.endTime}',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      for (final service in booking.services)
                        Text(
                          service.name.forLanguage(language),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      Text(
                        '${l10n.priceAmount(formatAmount(booking.totalPrice))} · ${l10n.durationMinutes(booking.totalDurationMin)}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        l10n.payAtSalon,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: context.colors.brass,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                SbButton(
                  label: l10n.cancelBooking,
                  variant: SbButtonVariant.secondary,
                  onPressed: allowed && !_loading ? _cancel : null,
                ),
                if (!allowed && booking.status == 'confirmed')
                  Padding(
                    padding: const EdgeInsetsDirectional.only(top: AppSpace.xs),
                    child: Text(
                      l10n.cancelTooLate,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                if (booking.status == 'cancelled')
                  Padding(
                    padding: const EdgeInsetsDirectional.only(top: AppSpace.xs),
                    child: Text(
                      l10n.bookingCancelled,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
