import 'package:flutter/material.dart';

import '../../core/motion/haptics.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_shadow.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/sb_pill_nav.dart';

class AdminDock extends StatelessWidget {
  const AdminDock({
    required this.index,
    required this.items,
    required this.onChanged,
    super.key,
  });

  static const height = 64.0;

  static double extent(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);
    return height * scale;
  }

  final int index;
  final List<SbNavItem> items;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final bar = extent(context) - AppSpace.sm;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sheet),
        border: Border.all(color: colors.mist),
        boxShadow: AppShadow.card(
          colors,
          dark: Theme.of(context).brightness == Brightness.dark,
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpace.xs),
        child: SizedBox(
          height: bar,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i += 1)
                Expanded(
                  child: _DockItem(
                    item: items[i],
                    selected: i == index,
                    reduce: reduce,
                    onTap: () {
                      if (i == index) return;
                      tick();
                      onChanged(i);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DockItem extends StatelessWidget {
  const _DockItem({
    required this.item,
    required this.selected,
    required this.reduce,
    required this.onTap,
  });

  final SbNavItem item;
  final bool selected;
  final bool reduce;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = selected ? colors.ink : colors.text;
    return Semantics(
      button: true,
      selected: selected,
      label: item.badge > 0 ? '${item.label} ${item.badge}' : item.label,
      child: Material(
        color: colors.surface.withValues(alpha: 0),
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.control),
            gradient: selected ? AppPalette.goldGradient : null,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.control),
            onTap: onTap,
            child: AnimatedContainer(
              duration: reduce ? Duration.zero : AppMotion.fast,
              curve: Curves.easeOutCubic,
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpace.xs,
                vertical: AppSpace.xs,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(item.icon, size: AppType.title, color: color),
                        if (item.badge > 0) ...[
                          const SizedBox(width: AppSpace.xs / 2),
                          _Notice(count: item.badge),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpace.xs / 2),
                    Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = colors.ink;
    final label = count > 99 ? '99+' : '$count';
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.clay,
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpace.xs / 2,
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
