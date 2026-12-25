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
    final colors = context.colors;
    final social = <Widget>[
      if (salon.facebook.trim().isNotEmpty)
        _SocialButton(
          mark: Icon(Icons.facebook, size: 30, color: colors.brass),
          label: l10n.followFacebook,
          onTap: () => _open(_social('facebook.com', salon.facebook)),
        ),
      if (salon.instagram.trim().isNotEmpty)
        _SocialButton(
          mark: CustomPaint(
            size: const Size(26, 26),
            painter: _InstagramPainter(colors.brass),
          ),
          label: l10n.followInstagram,
          onTap: () => _open(_social('instagram.com', salon.instagram)),
        ),
      if (salon.tiktok.trim().isNotEmpty)
        _SocialButton(
          mark: CustomPaint(
            size: const Size(24, 24),
            painter: _TikTokPainter(colors.brass),
          ),
          label: l10n.followTiktok,
          onTap: () => _open(_tiktok(salon.tiktok)),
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
          const SizedBox(height: AppSpace.md),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < social.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpace.md),
                  social[i],
                ],
              ],
            ),
          ),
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

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.mark,
    required this.label,
    required this.onTap,
  });

  final Widget mark;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: SizedBox(
          width: 88,
          child: Column(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.surface,
                  border: Border.all(color: colors.brass, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: colors.brass.withValues(alpha: 0.28),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: Center(child: mark),
                ),
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge,
              ),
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

Uri _tiktok(String value) {
  final text = value.trim();
  final parsed = Uri.tryParse(text);
  if (parsed != null && parsed.hasScheme) return parsed;
  final handle = text.replaceFirst(RegExp(r'^@'), '');
  return Uri.https('www.tiktok.com', '/@$handle');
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

class _InstagramPainter extends CustomPainter {
  const _InstagramPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final fill = Paint()..color = color;
    canvas.drawRRect(
      RRect.fromRectAndRadius(bounds.deflate(1.2), const Radius.circular(7)),
      stroke,
    );
    canvas.drawCircle(size.center(Offset.zero), size.width * 0.22, stroke);
    canvas.drawCircle(
      Offset(size.width * 0.73, size.height * 0.27),
      1.6,
      fill,
    );
  }

  @override
  bool shouldRepaint(covariant _InstagramPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _TikTokPainter extends CustomPainter {
  const _TikTokPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    void note(Offset shift, Color color) {
      canvas.save();
      canvas.translate(shift.dx, shift.dy);
      final w = size.width;
      final h = size.height;
      final path = Path()
        ..addOval(
          Rect.fromCenter(
            center: Offset(w * 0.36, h * 0.74),
            width: w * 0.36,
            height: h * 0.26,
          ),
        )
        ..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.48, h * 0.14, w * 0.12, h * 0.62),
            const Radius.circular(1),
          ),
        )
        ..moveTo(w * 0.60, h * 0.16)
        ..cubicTo(w * 0.96, h * 0.14, w * 0.94, h * 0.48, w * 0.66, h * 0.40)
        ..lineTo(w * 0.66, h * 0.28)
        ..cubicTo(w * 0.84, h * 0.32, w * 0.84, h * 0.20, w * 0.60, h * 0.22)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
      canvas.restore();
    }

    note(const Offset(-0.8, 0.8), color.withValues(alpha: 0.45));
    note(const Offset(0.8, -0.4), color.withValues(alpha: 0.7));
    note(Offset.zero, color);
  }

  @override
  bool shouldRepaint(covariant _TikTokPainter oldDelegate) =>
      oldDelegate.color != color;
}
