import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/pole_stripe_painter.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/navigation_chrome.dart';
import '../../core/widgets/sb_button.dart';

class PendingScreen extends StatelessWidget {
  const PendingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.pendingTitle),
        leading: const BackToHubButton(),
        leadingWidth: 140,
      ),
      body: ResponsiveCenter(
        child: ListView(
          children: [
            SizedBox(
              height: 180,
              child: PoleStripeBackdrop(
                child: Center(
                  child: Icon(
                    Icons.hourglass_top,
                    size: AppType.display,
                    color: colors.brass,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpace.md),
            Text(
              l10n.pendingTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpace.sm),
            Text(
              l10n.pendingBody,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSpace.lg),
            SbButton(
              label: l10n.backToLogin,
              onPressed: () => context.go('/login'),
              variant: SbButtonVariant.secondary,
            ),
          ],
        ),
      ),
    );
  }
}
