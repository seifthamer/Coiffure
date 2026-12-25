import 'package:flutter/material.dart';

import '../motion/haptics.dart';
import '../theme/app_colors.dart';
import '../theme/app_shadow.dart';
import '../theme/app_tokens.dart';

class SbNavItem {
  const SbNavItem({required this.icon, required this.label, this.badge = 0});

  final IconData icon;
  final String label;
  final int badge;
}

class SbPillNav extends StatelessWidget {
  const SbPillNav({
    required this.index,
    required this.items,
    required this.onChanged,
    super.key,
  });

  final int index;
  final List<SbNavItem> items;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final inset = MediaQuery.paddingOf(context).bottom;
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.45);
    final barHeight = (AppLayout.minTarget + AppSpace.xs) * scale;
    final dockRadius = BorderRadius.circular(AppRadius.sheet);
    final selected = index.clamp(0, items.length - 1);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.sm,
        0,
        AppSpace.sm,
        inset > 0 ? inset : AppSpace.xs,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: dockRadius,
          boxShadow: AppShadow.card(colors, dark: dark),
        ),
        child: Material(
          color: colors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: dockRadius,
            side: BorderSide(color: colors.mist),
          ),
          child: SizedBox(
            height: barHeight,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final slot = constraints.maxWidth / items.length;
                final showAllLabels = slot >= 96;
                return Padding(
                  padding: const EdgeInsets.all(AppSpace.xs / 2),
                  child: Row(
                    children: [
                      for (var i = 0; i < items.length; i += 1)
                        Expanded(
                          flex: showAllLabels || i != selected ? 1 : 2,
                          child: _NavSlot(
                            item: items[i],
                            selected: i == selected,
                            showLabel: showAllLabels || i == selected,
                            stacked: showAllLabels,
                            reduce: reduce,
                            onTap: () {
                              if (i == selected) return;
                              tick();
                              onChanged(i);
                            },
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _NavSlot extends StatelessWidget {
  const _NavSlot({
    required this.item,
    required this.selected,
    required this.showLabel,
    required this.stacked,
    required this.reduce,
    required this.onTap,
  });

  final SbNavItem item;
  final bool selected;
  final bool showLabel;
  final bool stacked;
  final bool reduce;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tint = selected ? colors.brass : colors.muted;
    final icon = Badge(
      isLabelVisible: item.badge > 0,
      backgroundColor: colors.gold,
      textColor: colors.ink,
      label: Text(item.badge > 99 ? '99+' : '${item.badge}'),
      child: Icon(item.icon, size: AppType.title, color: tint),
    );
    final label = Text(
      item.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: selected ? colors.gold : colors.muted,
        fontWeight: FontWeight.w600,
      ),
    );
    final content = !showLabel
        ? icon
        : stacked
        ? Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [icon, const SizedBox(height: 2), label],
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              const SizedBox(width: AppSpace.xs),
              Flexible(child: label),
            ],
          );
    return Semantics(
      button: true,
      selected: selected,
      label: item.badge > 0 ? '${item.label} ${item.badge}' : item.label,
      child: Material(
        color: selected
            ? colors.brass.withValues(alpha: 0.2)
            : colors.surface.withValues(alpha: 0),
        borderRadius: BorderRadius.circular(AppRadius.chip),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.chip),
          onTap: onTap,
          child: AnimatedContainer(
            duration: reduce ? Duration.zero : AppMotion.fast,
            curve: Curves.easeOutCubic,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
            child: content,
          ),
        ),
      ),
    );
  }
}
