import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';

class TimeChip extends StatelessWidget {
  const TimeChip({
    required this.time,
    required this.selected,
    required this.onTap,
    this.enabled = true,
    super.key,
  });

  final String time;
  final bool selected;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final active = enabled;
    final fill = selected ? null : colors.surface;
    final border = selected
        ? colors.brass
        : active
        ? colors.brass
        : colors.mist;
    final label = selected
        ? colors.ink
        : active
        ? colors.text
        : colors.text.withValues(alpha: 0.35);
    final radius = BorderRadius.circular(AppRadius.chip);
    return Semantics(
      button: active,
      enabled: active,
      selected: selected,
      label: time,
      child: Material(
        color: colors.surface.withValues(alpha: 0),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: border, width: 1.5),
        ),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: selected ? AppPalette.goldGradient : null,
            color: fill,
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: active ? onTap : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppLayout.minTarget),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.xs,
                  vertical: AppSpace.xs,
                ),
                child: Center(
                  child: Text(
                    time,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.labelLarge?.copyWith(color: label),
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
