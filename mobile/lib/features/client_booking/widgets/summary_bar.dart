import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/sb_button.dart';
import '../models.dart';

class SummaryBar extends StatelessWidget {
  const SummaryBar({
    required this.serviceCount,
    required this.price,
    required this.durationMin,
    required this.label,
    required this.onPressed,
    this.loading = false,
    super.key,
  });

  final int serviceCount;
  final num price;
  final int durationMin;
  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return Material(
      color: colors.surface,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpace.sm,
            AppSpace.xs,
            AppSpace.sm,
            AppSpace.xs,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final stacked = constraints.maxWidth < 480 || scale >= 1.2;
              final totals = _Totals(
                services: '$serviceCount',
                servicesLabel: l10n.servicesCountLabel,
                price: l10n.priceAmount(formatAmount(price)),
                priceLabel: l10n.priceLabel,
                duration: l10n.durationMinutes(durationMin),
                durationLabel: l10n.durationLabel,
              );
              final button = SbButton(
                label: label,
                onPressed: onPressed,
                loading: loading,
              );
              if (stacked) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    totals,
                    const SizedBox(height: AppSpace.xs),
                    button,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: totals),
                  const SizedBox(width: AppSpace.sm),
                  Flexible(child: button),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals({
    required this.services,
    required this.servicesLabel,
    required this.price,
    required this.priceLabel,
    required this.duration,
    required this.durationLabel,
  });

  final String services;
  final String servicesLabel;
  final String price;
  final String priceLabel;
  final String duration;
  final String durationLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Expanded(
          child: _Stat(label: servicesLabel, value: services),
        ),
        Expanded(
          child: _Stat(label: durationLabel, value: duration),
        ),
        Expanded(
          child: _Stat(
            label: priceLabel,
            value: price,
            valueColor: colors.brass,
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(color: valueColor),
        ),
      ],
    );
  }
}
