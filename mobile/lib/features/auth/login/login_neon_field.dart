import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import 'login_style.dart';

class LoginNeonField extends StatefulWidget {
  const LoginNeonField({
    required this.controller,
    required this.label,
    required this.icon,
    this.errorText,
    this.hint,
    this.obscure = false,
    this.onToggleObscure,
    this.obscureLabel,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onSubmitted,
    this.enabled = true,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? errorText;
  final String? hint;
  final bool obscure;
  final VoidCallback? onToggleObscure;
  final String? obscureLabel;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;

  @override
  State<LoginNeonField> createState() => _LoginNeonFieldState();
}

class _LoginNeonFieldState extends State<LoginNeonField> {
  late final FocusNode _focus;
  var _focused = false;

  @override
  void initState() {
    super.initState();
    _focus = FocusNode();
    _focus.addListener(_onFocus);
  }

  void _onFocus() {
    if (_focused == _focus.hasFocus) return;
    setState(() => _focused = _focus.hasFocus);
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final error = widget.errorText;
    final glow = _focused && error == null;
    final muted = colors.text.withValues(alpha: 0.55);
    final borderColor = error != null
        ? colors.clay
        : (glow ? colors.brass : colors.mist);
    final radius = BorderRadius.circular(AppRadius.control);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedContainer(
          duration: reduce ? Duration.zero : AppMotion.fast,
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: colors.surface.withValues(alpha: 0.72),
            borderRadius: radius,
            border: Border.all(color: borderColor, width: glow ? 1.5 : 1),
            boxShadow: glow && !reduce
                ? [
                    BoxShadow(
                      color: colors.brass.withValues(alpha: 0.28),
                      blurRadius: 18,
                    ),
                    BoxShadow(
                      color: colors.gold.withValues(alpha: 0.22),
                      blurRadius: 22,
                    ),
                  ]
                : null,
          ),
          child: TextField(
            controller: widget.controller,
            focusNode: _focus,
            enabled: widget.enabled,
            obscureText: widget.obscure,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            autofillHints: widget.autofillHints,
            autocorrect: false,
            enableSuggestions: !widget.obscure,
            cursorColor: colors.brass,
            style: loginText(context, size: AppType.body, color: colors.text),
            onSubmitted: widget.onSubmitted,
            decoration: InputDecoration(
              hintText: widget.label,
              hintStyle: loginText(context, size: AppType.body, color: muted),
              filled: false,
              border: InputBorder.none,
              contentPadding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpace.sm,
                vertical: AppSpace.sm,
              ),
              prefixIcon: Icon(
                widget.icon,
                size: AppType.title,
                color: glow ? colors.brass : muted,
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: AppLayout.minTarget,
                minHeight: AppLayout.minTarget,
              ),
              suffixIcon: widget.onToggleObscure == null
                  ? null
                  : IconButton(
                      onPressed: widget.enabled ? widget.onToggleObscure : null,
                      tooltip: widget.obscureLabel,
                      icon: Icon(
                        widget.obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: AppType.title,
                        color: muted,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: AppLayout.minTarget,
                        minHeight: AppLayout.minTarget,
                      ),
                    ),
            ),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: AppSpace.xs),
          Text(
            error,
            style: loginText(
              context,
              size: AppType.caption,
              color: colors.clay,
              height: 1.4,
            ),
          ),
        ] else if (widget.hint != null) ...[
          const SizedBox(height: AppSpace.xs),
          Text(
            widget.hint!,
            style: loginText(
              context,
              size: AppType.caption,
              color: muted,
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }
}
