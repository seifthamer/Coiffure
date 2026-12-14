import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import 'sb_prompt.dart';

Future<bool> confirmLogout(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => SbPrompt(
      icon: Icons.logout_rounded,
      title: l10n.logoutTitle,
      body: l10n.logoutBody,
      confirmLabel: l10n.logout,
      cancelLabel: l10n.cancel,
      tone: SbPromptTone.clay,
    ),
  );
  return answer == true;
}
