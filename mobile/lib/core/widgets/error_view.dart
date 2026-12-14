import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../theme/app_tokens.dart';
import 'sb_button.dart';
import 'server_status_screens.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({required this.message, required this.onRetry, super.key});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (message == l10n.errorNetwork) {
      return ServerUnreachableView(onRetry: onRetry);
    }
    return Padding(
      padding: const EdgeInsets.all(AppSpace.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpace.sm),
          SbButton(
            label: l10n.retry,
            onPressed: onRetry,
            variant: SbButtonVariant.secondary,
          ),
        ],
      ),
    );
  }
}
