import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/sb_prompt.dart';
import '../../core/widgets/sb_toast.dart';

enum MapStyle { street, satellite }

enum _LocationAsk { explain, servicesOff, blocked }

/// Reads the phone position. Asks with our dialog before the system prompt,
/// and offers the phone settings when location is off or blocked.
Future<LatLng?> readMyPosition(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final servicesOn = await Geolocator.isLocationServiceEnabled();
  if (!context.mounted) return null;
  if (!servicesOn) {
    final open = await _ask(context, _LocationAsk.servicesOff);
    if (open) await Geolocator.openLocationSettings();
    return null;
  }

  var permission = await Geolocator.checkPermission();
  if (!context.mounted) return null;
  if (permission == LocationPermission.deniedForever) {
    final open = await _ask(context, _LocationAsk.blocked);
    if (open) await Geolocator.openAppSettings();
    return null;
  }
  if (permission == LocationPermission.denied) {
    final go = await _ask(context, _LocationAsk.explain);
    if (!go || !context.mounted) return null;
    permission = await Geolocator.requestPermission();
    if (!context.mounted) return null;
    if (permission == LocationPermission.denied) {
      showSbToast(context, l10n.locationDenied, kind: SbToastKind.error);
      return null;
    }
    if (permission == LocationPermission.deniedForever) {
      final open = await _ask(context, _LocationAsk.blocked);
      if (open) await Geolocator.openAppSettings();
      return null;
    }
  }

  try {
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return LatLng(position.latitude, position.longitude);
  } catch (_) {
    if (context.mounted) {
      showSbToast(context, l10n.locationFailed, kind: SbToastKind.error);
    }
    return null;
  }
}

Future<MapStyle?> pickMapStyle(BuildContext context, MapStyle current) {
  final l10n = AppLocalizations.of(context);
  return showDialog<MapStyle>(
    context: context,
    builder: (context) {
      return SbPrompt(
        icon: Icons.layers_rounded,
        title: l10n.mapStyleTitle,
        cancelLabel: l10n.cancel,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _StyleChoice(
              icon: Icons.map_rounded,
              label: l10n.mapStyleStreet,
              selected: current == MapStyle.street,
              onTap: () => Navigator.pop(context, MapStyle.street),
            ),
            const SizedBox(height: AppSpace.xs),
            _StyleChoice(
              icon: Icons.satellite_alt_rounded,
              label: l10n.mapStyleSatellite,
              selected: current == MapStyle.satellite,
              onTap: () => Navigator.pop(context, MapStyle.satellite),
            ),
          ],
        ),
      );
    },
  );
}

Future<bool> _ask(BuildContext context, _LocationAsk ask) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => _LocationDialog(ask: ask),
  );
  return answer == true;
}

class _LocationDialog extends StatelessWidget {
  const _LocationDialog({required this.ask});

  final _LocationAsk ask;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = switch (ask) {
      _LocationAsk.explain => l10n.locationExplainTitle,
      _LocationAsk.servicesOff => l10n.locationOffTitle,
      _LocationAsk.blocked => l10n.locationBlockedTitle,
    };
    final body = switch (ask) {
      _LocationAsk.explain => l10n.locationExplainBody,
      _LocationAsk.servicesOff => l10n.locationOffBody,
      _LocationAsk.blocked => l10n.locationBlockedBody,
    };
    final action = ask == _LocationAsk.explain
        ? l10n.continueAction
        : l10n.openSettings;
    return SbPrompt(
      icon: Icons.my_location_rounded,
      title: title,
      body: body,
      confirmLabel: action,
      cancelLabel: l10n.cancel,
    );
  }
}

class _StyleChoice extends StatelessWidget {
  const _StyleChoice({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: selected ? colors.brass.withValues(alpha: 0.16) : colors.bone,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        side: BorderSide(
          color: selected ? colors.brass : colors.mist,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppLayout.minTarget),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpace.sm,
              vertical: AppSpace.xs,
            ),
            child: Row(
              children: [
                Icon(icon, color: colors.brass),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                if (selected) Icon(Icons.check_rounded, color: colors.brass),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
