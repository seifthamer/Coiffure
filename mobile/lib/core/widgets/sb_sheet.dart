import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// A bottom sheet body: title, optional note, then the fields.
class SbSheet extends StatelessWidget {
  const SbSheet({
    required this.title,
    required this.children,
    this.hint,
    super.key,
  });

  final String title;
  final String? hint;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = (MediaQuery.sizeOf(context).height - inset) * 0.92;
    return Padding(
      padding: EdgeInsets.only(bottom: inset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpace.sm,
            AppSpace.xs,
            AppSpace.sm,
            AppSpace.sm,
          ),
          children: [
            Text(title, style: Theme.of(context).textTheme.headlineMedium),
            if (hint != null && hint!.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpace.xs),
              Text(hint!, style: Theme.of(context).textTheme.bodyMedium),
            ],
            const SizedBox(height: AppSpace.md),
            ...children,
          ],
        ),
      ),
    );
  }
}
