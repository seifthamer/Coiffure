import 'package:flutter/material.dart';

import '../motion/haptics.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'sb_button.dart';

enum SbPromptTone { brass, clay }

class SbPrompt extends StatelessWidget {
  const SbPrompt({
    required this.icon,
    required this.title,
    this.body,
    this.child,
    this.confirmLabel,
    this.cancelLabel,
    this.tone = SbPromptTone.brass,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? body;
  final Widget? child;
  final String? confirmLabel;
  final String? cancelLabel;
  final SbPromptTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = tone == SbPromptTone.clay ? colors.clay : colors.brass;
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return Dialog(
      insetPadding: EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.md,
        AppSpace.lg,
        AppSpace.md + inset,
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpace.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(AppSpace.sm),
                    child: Icon(icon, color: accent, size: AppType.headline),
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.sm),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              if (body != null && body!.trim().isNotEmpty) ...[
                const SizedBox(height: AppSpace.xs),
                Text(
                  body!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              if (child != null) ...[
                const SizedBox(height: AppSpace.md),
                child!,
              ],
              if (confirmLabel != null) ...[
                const SizedBox(height: AppSpace.md),
                if (tone == SbPromptTone.clay)
                  _ClayButton(
                    label: confirmLabel!,
                    onPressed: () => Navigator.pop(context, true),
                  )
                else
                  SbButton(
                    label: confirmLabel!,
                    onPressed: () => Navigator.pop(context, true),
                  ),
              ],
              if (cancelLabel != null) ...[
                SizedBox(
                  height: confirmLabel == null ? AppSpace.md : AppSpace.sm,
                ),
                SbButton(
                  label: cancelLabel!,
                  variant: SbButtonVariant.secondary,
                  onPressed: () => Navigator.pop(context, false),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ClayButton extends StatelessWidget {
  const _ClayButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = Theme.of(context).brightness == Brightness.dark
        ? colors.ink
        : colors.bone;
    final radius = BorderRadius.circular(AppRadius.control);
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: colors.clay,
        borderRadius: radius,
        child: InkWell(
          onTap: () {
            buzz();
            onPressed();
          },
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppLayout.buttonHeight,
              minWidth: AppLayout.minTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
              child: Center(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(color: foreground),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
