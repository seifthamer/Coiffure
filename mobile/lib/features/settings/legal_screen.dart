import 'package:flutter/material.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/responsive.dart';

enum LegalKind { privacy, terms }

class LegalScreen extends StatelessWidget {
  const LegalScreen({required this.kind, super.key});

  final LegalKind kind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sections = switch (kind) {
      LegalKind.privacy => _privacy(l10n),
      LegalKind.terms => _terms(l10n),
    };
    final title = switch (kind) {
      LegalKind.privacy => l10n.privacy,
      LegalKind.terms => l10n.terms,
    };
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ResponsiveCenter(
        child: ListView(
          padding: const EdgeInsetsDirectional.all(AppSpace.sm),
          children: [
            Text(
              l10n.legalUpdated,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpace.md),
            for (final section in sections) ...[
              Text(
                section.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpace.xs),
              Text(section.body, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: AppSpace.md),
            ],
          ],
        ),
      ),
    );
  }
}

class _Section {
  const _Section(this.title, this.body);

  final String title;
  final String body;
}

List<_Section> _privacy(AppLocalizations l10n) {
  return [
    _Section(l10n.privacyWhoTitle, l10n.privacyWhoBody),
    _Section(l10n.privacyDataTitle, l10n.privacyDataBody),
    _Section(l10n.privacyUseTitle, l10n.privacyUseBody),
    _Section(l10n.privacyShareTitle, l10n.privacyShareBody),
    _Section(l10n.privacyKeepTitle, l10n.privacyKeepBody),
    _Section(l10n.privacyRightsTitle, l10n.privacyRightsBody),
  ];
}

List<_Section> _terms(AppLocalizations l10n) {
  return [
    _Section(l10n.termsServiceTitle, l10n.termsServiceBody),
    _Section(l10n.termsAccountTitle, l10n.termsAccountBody),
    _Section(l10n.termsBookingTitle, l10n.termsBookingBody),
    _Section(l10n.termsPayTitle, l10n.termsPayBody),
    _Section(l10n.termsCancelTitle, l10n.termsCancelBody),
    _Section(l10n.termsChangesTitle, l10n.termsChangesBody),
  ];
}
