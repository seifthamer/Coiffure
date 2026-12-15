import 'package:bottom_navy_bar/bottom_navy_bar.dart';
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
    final labelStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
      fontWeight: FontWeight.w600,
    );
    final dockRadius = BorderRadius.circular(AppRadius.sheet);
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
        child: ClipRRect(
          borderRadius: dockRadius,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border.all(color: colors.mist),
              borderRadius: dockRadius,
            ),
            child: BottomNavyBar(
              selectedIndex: index,
              showElevation: false,
              backgroundColor: colors.surface,
              iconSize: AppType.title,
              itemCornerRadius: AppRadius.chip,
              containerHeight: AppLayout.minTarget + AppSpace.sm,
              animationDuration: reduce ? Duration.zero : AppMotion.normal,
              curve: Curves.easeOutCubic,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              onItemSelected: (value) {
                if (value == index) return;
                tick();
                onChanged(value);
              },
              items: [
                for (final item in items)
                  BottomNavyBarItem(
                    icon: Badge(
                      isLabelVisible: item.badge > 0,
                      backgroundColor: colors.clay,
                      label: Text(item.badge > 99 ? '99+' : '${item.badge}'),
                      child: Icon(item.icon),
                    ),
                    title: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: labelStyle,
                    ),
                    activeColor: colors.brass,
                    inactiveColor: colors.text,
                    textAlign: TextAlign.start,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
