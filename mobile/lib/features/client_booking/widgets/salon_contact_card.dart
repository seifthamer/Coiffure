import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/models/salon.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/sb_direction_icon.dart';
import 'address_map_field.dart';
import 'hours_panel.dart';

class SalonContactCard extends StatelessWidget {
  const SalonContactCard({required this.salon, super.key});

  final Salon salon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hours = salon.openingHours;
    final rows = <Widget>[
      if (salon.phone.trim().isNotEmpty)
        _ContactRow(
          icon: Icons.call_rounded,
          label: l10n.callSalon,
          value: salon.phone,
          onTap: () => _open(Uri.parse('tel:${salon.phone}')),
        ),
      if (salon.whatsapp.trim().isNotEmpty)
        _ContactRow(
          icon: Icons.chat_rounded,
          label: l10n.messageWhatsapp,
          value: salon.whatsapp,
          onTap: () => _open(_whatsapp(salon.whatsapp)),
        ),
      if (salon.address.trim().isNotEmpty)
        _ContactRow(
          icon: Icons.place_rounded,
          label: l10n.addressLabel,
          value: salon.address,
        ),
    ];
    final social = <Widget>[
      if (salon.facebook.trim().isNotEmpty)
        _SocialChip(
          icon: Icons.facebook,
          label: l10n.followFacebook,
          onTap: () => _open(_social('facebook.com', salon.facebook)),
        ),
      if (salon.instagram.trim().isNotEmpty)
        _SocialChip(
          icon: Icons.camera_alt_rounded,
          label: l10n.followInstagram,
          onTap: () => _open(_social('instagram.com', salon.instagram)),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.salonReach, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpace.xs),
        for (final row in rows) ...[row, const SizedBox(height: AppSpace.xs)],
        if (hours.isNotEmpty) ...[
          HoursPanel(salon: salon),
          const SizedBox(height: AppSpace.sm),
        ],
        MapLinkTile(
          link: salon.mapLink,
          fallbackAddress: salon.address,
          title: salon.name,
        ),
        if (social.isNotEmpty) ...[
          const SizedBox(height: AppSpace.sm),
          Wrap(spacing: AppSpace.xs, runSpacing: AppSpace.xs, children: social),
        ],
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        side: BorderSide(color: colors.mist),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpace.sm,
            vertical: AppSpace.xs,
          ),
          child: Row(
            children: [
              Container(
                width: AppLayout.minTarget,
                height: AppLayout.minTarget,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.brass.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: colors.brass),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      value,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: AppSpace.xs),
                SbDirectionIcon(color: colors.brass, size: AppType.body),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SocialChip extends StatelessWidget {
  const _SocialChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.brass.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(AppRadius.chip),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpace.sm,
            vertical: AppSpace.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: AppType.body, color: colors.brass),
              const SizedBox(width: AppSpace.xs),
              Text(label, style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
        ),
      ),
    );
  }
}

Uri _whatsapp(String phone) {
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  return Uri.parse('https://wa.me/$digits');
}

Uri _social(String host, String value) {
  final text = value.trim();
  final parsed = Uri.tryParse(text);
  if (parsed != null && parsed.hasScheme) return parsed;
  final handle = text.replaceFirst(RegExp(r'^@'), '');
  return Uri.https(host, '/$handle');
}

Future<void> _open(Uri uri) async {
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
}
