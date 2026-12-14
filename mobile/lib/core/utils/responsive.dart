import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

enum WindowSize { compact, medium }

WindowSize windowSizeOf(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width < AppLayout.compact) return WindowSize.compact;
  return WindowSize.medium;
}

class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({required this.child, this.padding, super.key});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final medium = windowSizeOf(context) == WindowSize.medium;
    final fallback = EdgeInsets.symmetric(
      horizontal: medium ? AppSpace.lg : AppSpace.sm,
      vertical: medium ? AppSpace.md : AppSpace.sm,
    );
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppLayout.contentMax),
          child: Padding(padding: padding ?? fallback, child: child),
        ),
      ),
    );
  }
}
