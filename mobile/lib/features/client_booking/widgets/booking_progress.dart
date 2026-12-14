import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';

class BookingProgress extends StatelessWidget {
  const BookingProgress({required this.step, this.total = 4, super.key});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final label = l10n.stepProgress(step + 1, total);
    return Semantics(
      label: label,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpace.sm,
          AppSpace.xs,
          AppSpace.sm,
          AppSpace.xs,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                for (var index = 0; index < total; index += 1)
                  Expanded(
                    child: AnimatedContainer(
                      duration: reduce ? Duration.zero : AppMotion.normal,
                      curve: Curves.easeOutCubic,
                      height: 4,
                      margin: EdgeInsetsDirectional.only(
                        end: index == total - 1 ? 0 : AppSpace.xs,
                      ),
                      decoration: BoxDecoration(
                        color: index <= step ? colors.brass : colors.mist,
                        borderRadius: BorderRadius.circular(AppRadius.chip),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpace.xs),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
