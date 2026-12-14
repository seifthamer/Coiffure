import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

class SbTextField extends StatelessWidget {
  const SbTextField({
    required this.controller,
    required this.label,
    this.errorText,
    this.hint,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.onToggleObscure,
    this.obscureLabel,
    this.maxLines = 1,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
    this.prefix,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String? errorText;
  final String? hint;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final VoidCallback? onToggleObscure;
  final String? obscureLabel;
  final int maxLines;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;
  final Widget? prefix;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.control);
    final border = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: colors.mist),
    );
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      maxLines: maxLines,
      textCapitalization: textCapitalization,
      onChanged: onChanged,
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        helperText: hint,
        errorText: errorText,
        filled: true,
        fillColor: colors.surface,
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
        labelStyle: Theme.of(context).textTheme.bodyMedium,
        helperStyle: Theme.of(context).textTheme.bodySmall,
        errorStyle: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: colors.clay),
        prefixIcon: prefix,
        prefixIconConstraints: prefix == null
            ? null
            : const BoxConstraints(
                minWidth: AppLayout.minTarget,
                minHeight: AppLayout.minTarget,
              ),
        suffixIcon: onToggleObscure == null
            ? null
            : IconButton(
                onPressed: onToggleObscure,
                tooltip: obscureLabel,
                icon: Icon(
                  obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                constraints: const BoxConstraints(
                  minWidth: AppLayout.minTarget,
                  minHeight: AppLayout.minTarget,
                ),
              ),
      ),
    );
  }
}
