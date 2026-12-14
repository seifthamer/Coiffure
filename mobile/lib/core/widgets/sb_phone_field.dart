import 'package:flutter/material.dart';
import 'package:phone_input/phone_input_package.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

PhoneNumber? phoneNumberFrom(String? raw) {
  final text = (raw ?? '').replaceAll(RegExp(r'[\s-]'), '');
  if (text.isEmpty) return null;
  try {
    return PhoneNumber.parse(text, destinationCountry: IsoCode.TN);
  } catch (_) {
    final digits = text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return null;
    return PhoneNumber(isoCode: IsoCode.TN, nsn: digits);
  }
}

String? tunisiaPhone(PhoneNumber? number) {
  if (number == null || !RegExp(r'^\d{8}$').hasMatch(number.nsn)) return null;
  if (number.isoCode != IsoCode.TN) return null;
  return number.international;
}

class SbPhoneField extends StatefulWidget {
  const SbPhoneField({
    required this.controller,
    required this.label,
    this.errorText,
    this.hint,
    this.textInputAction,
    this.onChanged,
    this.glass = false,
    super.key,
  });

  final PhoneController controller;
  final String label;
  final String? errorText;
  final String? hint;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final bool glass;

  @override
  State<SbPhoneField> createState() => _SbPhoneFieldState();
}

class _SbPhoneFieldState extends State<SbPhoneField> {
  final _fieldKey = GlobalKey<FormFieldState<PhoneNumber>>();

  @override
  void initState() {
    super.initState();
    _showError();
  }

  @override
  void didUpdateWidget(covariant SbPhoneField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorText != oldWidget.errorText) _showError();
  }

  void _showError() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fieldKey.currentState?.validate();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.control);
    final border = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: colors.mist),
    );
    final text = Theme.of(
      context,
    ).textTheme.bodyLarge?.copyWith(color: widget.glass ? colors.text : null);
    final muted = colors.text.withValues(alpha: 0.55);
    return PhoneInput(
      key: _fieldKey,
      controller: widget.controller,
      defaultCountry: IsoCode.TN,
      shouldFormat: true,
      showFlagInInput: true,
      showArrow: true,
      flagSize: AppType.title,
      flagShape: BoxShape.circle,
      isCountrySelectionEnabled: true,
      autovalidateMode: AutovalidateMode.disabled,
      keyboardType: TextInputType.phone,
      textInputAction: widget.textInputAction,
      style: text,
      countryCodeStyle: text,
      validator: (_) => widget.errorText,
      onChanged: (number) {
        final value = number == null || number.nsn.isEmpty
            ? ''
            : number.international;
        widget.onChanged?.call(value);
      },
      countrySelectorNavigator: const CountrySelectorNavigator.modalBottomSheet(
        favorites: [IsoCode.TN],
        showCountryCode: true,
        showCountryFlag: true,
        showCountryName: true,
      ),
      decoration: InputDecoration(
        labelText: widget.glass ? null : widget.label,
        hintText: widget.glass ? widget.label : null,
        helperText: widget.hint,
        filled: true,
        fillColor: widget.glass
            ? colors.surface.withValues(alpha: 0.72)
            : colors.surface,
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpace.sm,
          vertical: AppSpace.xs,
        ),
        constraints: const BoxConstraints(minHeight: AppLayout.minTarget),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: colors.brass, width: 1.5),
        ),
        errorBorder: border.copyWith(
          borderSide: BorderSide(color: colors.clay),
        ),
        focusedErrorBorder: border.copyWith(
          borderSide: BorderSide(color: colors.clay, width: 1.5),
        ),
        hintStyle: Theme.of(
          context,
        ).textTheme.bodyLarge?.copyWith(color: muted),
        labelStyle: Theme.of(context).textTheme.bodyMedium,
        helperStyle: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: widget.glass ? muted : null),
        errorStyle: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: colors.clay),
      ),
    );
  }
}
