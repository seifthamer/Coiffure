import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';

class SbChip extends StatelessWidget {
  const SbChip({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shape = StadiumBorder(
      side: BorderSide(color: selected ? colors.brass : colors.mist),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: colors.surface.withValues(alpha: 0),
        shape: shape,
        child: Ink(
          decoration: ShapeDecoration(
            shape: shape,
            gradient: selected ? AppPalette.goldGradient : null,
            color: selected ? null : colors.surface,
          ),
          child: InkWell(
            customBorder: shape,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppLayout.minTarget,
                minWidth: AppLayout.minTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.sm,
                  vertical: AppSpace.xs,
                ),
                child: Center(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: selected ? colors.ink : colors.text,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
