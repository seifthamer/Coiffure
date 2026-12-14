import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'sb_button.dart';

class ServerUnreachableView extends StatelessWidget {
  const ServerUnreachableView({
    required this.onRetry,
    this.loading = false,
    super.key,
  });

  final VoidCallback onRetry;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.all(AppSpace.md),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_off_rounded, size: 48, color: colors.clay),
          const SizedBox(height: AppSpace.sm),
          Text(
            l10n.serverUnreachableTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            l10n.errorNetwork,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpace.md),
          SbButton(
            label: l10n.retry,
            loading: loading,
            onPressed: loading ? null : onRetry,
          ),
        ],
      ),
    );
  }
}

class ApiConfigErrorScreen extends StatelessWidget {
  const ApiConfigErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.md),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppLayout.contentMax),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.settings_rounded, size: 48, color: colors.brass),
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    l10n.apiConfigTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    l10n.apiConfigBody,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
