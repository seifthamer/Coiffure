import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/sb_prompt.dart';
import '../client_booking/models.dart';

export '../../core/motion/haptics.dart' show buzz;

Color statusColor(AppColors colors, String status) {
  return switch (status) {
    'completed' => colors.moss,
    'cancelled' => colors.clay,
    'no_show' => colors.mist,
    _ => colors.brass,
  };
}

Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  String? body,
}) async {
  final l10n = AppLocalizations.of(context);
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => SbPrompt(
      icon: Icons.priority_high_rounded,
      title: title,
      body: body,
      confirmLabel: l10n.confirmAction,
      cancelLabel: l10n.cancel,
      tone: SbPromptTone.clay,
    ),
  );
  return answer == true;
}

Future<void> callPhone(String phone) {
  return launchUrl(Uri(scheme: 'tel', path: phone));
}

Future<void> openLink(String url) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null || !uri.hasScheme) return Future.value();
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

Future<void> openWhatsapp(String phone) {
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  return launchUrl(
    Uri.parse('https://wa.me/$digits'),
    mode: LaunchMode.externalApplication,
  );
}

String serviceNames(List<ServiceSnapshot> services, String language) {
  return services
      .map((service) => service.name.forLanguage(language))
      .join(', ');
}

String money(AppLocalizations l10n, num price) =>
    l10n.priceAmount(formatAmount(price));
