import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/sb_button.dart';
import '../../../core/widgets/sb_text_field.dart';
import '../../../core/widgets/sb_toast.dart';
import '../map_screen.dart';
import '../place_search.dart';

class AddressMapField extends StatefulWidget {
  const AddressMapField({
    required this.address,
    required this.mapLink,
    this.addressError,
    this.mapError,
    this.onAddress,
    this.onMapLink,
    this.mapPreview = true,
    super.key,
  });

  final TextEditingController address;
  final TextEditingController mapLink;
  final String? addressError;
  final String? mapError;
  final ValueChanged<String>? onAddress;
  final ValueChanged<String>? onMapLink;

  /// When false, a button opens [MapScreen] instead of drawing a map here.
  final bool mapPreview;

  @override
  State<AddressMapField> createState() => _AddressMapFieldState();
}

class _AddressMapFieldState extends State<AddressMapField> {
  Timer? _debounce;
  var _hits = const <PlaceHit>[];
  var _searching = false;

  @override
  void initState() {
    super.initState();
    widget.address.addListener(_refresh);
    widget.mapLink.addListener(_refresh);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    widget.address.removeListener(_refresh);
    widget.mapLink.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _onAddress(String value) {
    widget.onAddress?.call(value);
    if (pointFromMapLink(widget.mapLink.text) != null) {
      widget.mapLink.clear();
      widget.onMapLink?.call('');
    }
    _debounce?.cancel();
    final query = value.trim();
    if (query.length < 3) {
      setState(() {
        _hits = const [];
        _searching = false;
      });
      return;
    }
    setState(() => _searching = true);
    _debounce = Timer(const Duration(milliseconds: 450), () => _search(query));
  }

  Future<void> _search(String query) async {
    final language = Localizations.localeOf(context).languageCode;
    try {
      final hits = await searchPlaces(query, language);
      if (!mounted || widget.address.text.trim() != query) return;
      setState(() {
        _hits = hits;
        _searching = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _searching = false);
    }
  }

  void _choose(PlaceHit hit) {
    FocusScope.of(context).unfocus();
    _apply(hit.label, hit.point);
    setState(() => _hits = const []);
  }

  void _apply(String label, LatLng point) {
    widget.address.text = label;
    widget.onAddress?.call(label);
    final link = googleMapsLink(point);
    widget.mapLink.text = link;
    widget.onMapLink?.call(link);
  }

  Future<void> _openPicker() async {
    final l10n = AppLocalizations.of(context);
    var point = pointFromMapLink(widget.mapLink.text);
    var chosen = point != null;
    if (point == null && widget.address.text.trim().length >= 3) {
      try {
        final language = Localizations.localeOf(context).languageCode;
        final hits = await searchPlaces(widget.address.text.trim(), language);
        if (hits.isNotEmpty) {
          point = hits.first.point;
          chosen = true;
        }
      } catch (_) {}
    }
    if (!mounted) return;
    final known = widget.address.text.trim();
    final picked = await Navigator.of(context).push<MapSelection>(
      MaterialPageRoute(
        builder: (_) => MapScreen(
          point: point ?? tunisiaCenter,
          title: known.isEmpty ? l10n.pickOnMap : known,
          selecting: true,
          chosen: chosen,
        ),
      ),
    );
    if (picked == null || !mounted) return;
    _apply(picked.label, picked.point);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SbTextField(
          controller: widget.address,
          label: l10n.addressLabel,
          hint: l10n.pickOnMap,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          maxLines: 2,
          errorText: widget.addressError,
          onChanged: _onAddress,
        ),
        if (_searching) ...[
          const SizedBox(height: AppSpace.xs),
          const LinearProgressIndicator(minHeight: 2),
        ],
        if (_hits.isNotEmpty) ...[
          const SizedBox(height: AppSpace.xs),
          Material(
            color: colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.control),
              side: BorderSide(color: colors.mist),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final hit in _hits)
                  InkWell(
                    onTap: () => _choose(hit),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpace.sm,
                        vertical: AppSpace.xs,
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.place_rounded, color: colors.brass),
                          const SizedBox(width: AppSpace.sm),
                          Expanded(
                            child: Text(
                              hit.label,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpace.sm),
        if (widget.mapPreview)
          MapLinkTile(
            link: widget.mapLink.text,
            fallbackAddress: widget.address.text,
            title: widget.address.text,
            errorText: widget.mapError,
          )
        else ...[
          SbButton(
            label: l10n.pickOnMap,
            variant: SbButtonVariant.secondary,
            onPressed: _openPicker,
          ),
          if (widget.mapLink.text.trim().isNotEmpty &&
              widget.address.text.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpace.xs),
            Text(
              widget.address.text.trim(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          if (widget.mapError != null) ...[
            const SizedBox(height: AppSpace.xs),
            Text(
              widget.mapError!,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: colors.clay),
            ),
          ],
        ],
      ],
    );
  }
}

class MapLinkTile extends StatelessWidget {
  const MapLinkTile({
    required this.link,
    this.fallbackAddress = '',
    this.title = '',
    this.errorText,
    super.key,
  });

  final String link;
  final String fallbackAddress;
  final String title;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return _PlaceMap(
      link: link,
      address: fallbackAddress,
      title: title,
      errorText: errorText,
    );
  }
}

class _PlaceMap extends StatefulWidget {
  const _PlaceMap({
    required this.link,
    required this.address,
    required this.title,
    this.errorText,
  });

  final String link;
  final String address;
  final String title;
  final String? errorText;

  @override
  State<_PlaceMap> createState() => _PlaceMapState();
}

class _PlaceMapState extends State<_PlaceMap> {
  LatLng? _point;
  var _loading = false;
  var _token = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _resolve();
    });
  }

  @override
  void didUpdateWidget(covariant _PlaceMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.link != widget.link || oldWidget.address != widget.address) {
      _resolve();
    }
  }

  Future<void> _resolve() async {
    final token = ++_token;
    final parsed = pointFromMapLink(widget.link);
    if (parsed != null) {
      setState(() {
        _point = parsed;
        _loading = false;
      });
      return;
    }
    final query = placeQuery(widget.link, widget.address);
    if (query.length < 3) {
      setState(() {
        _point = null;
        _loading = false;
      });
      return;
    }
    setState(() => _loading = true);
    try {
      final language = Localizations.localeOf(context).languageCode;
      final hits = await searchPlaces(query, language);
      if (!mounted || token != _token) return;
      setState(() {
        _point = hits.isEmpty ? null : hits.first.point;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || token != _token) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final point = _point;
    final canRoute = point != null || widget.address.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(
              color: widget.errorText == null ? colors.brass : colors.clay,
              width: widget.errorText == null ? 1 : 1.5,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.card - 1),
            child: SizedBox(
              height: 200,
              child: point == null
                  ? ColoredBox(
                      color: colors.surface,
                      child: Center(
                        child: _loading
                            ? const CircularProgressIndicator()
                            : Padding(
                                padding: const EdgeInsetsDirectional.all(
                                  AppSpace.sm,
                                ),
                                child: Text(
                                  l10n.mapLinkWaiting,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                      ),
                    )
                  : Stack(
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _openMap(point),
                          child: Semantics(
                            button: true,
                            label: l10n.openMap,
                            child: AbsorbPointer(
                              child: FlutterMap(
                                key: ValueKey(
                                  '${point.latitude.toStringAsFixed(5)},${point.longitude.toStringAsFixed(5)}',
                                ),
                                options: MapOptions(
                                  initialCenter: point,
                                  initialZoom: 15,
                                  minZoom: 4,
                                  maxZoom: 18,
                                  interactionOptions: const InteractionOptions(
                                    flags: InteractiveFlag.none,
                                  ),
                                ),
                                children: [
                                  const StreetTileLayer(),
                                  MarkerLayer(
                                    markers: [placeMarker(point, colors.brass)],
                                  ),
                                  const Align(
                                    alignment: AlignmentDirectional.bottomStart,
                                    child: Padding(
                                      padding: EdgeInsetsDirectional.only(
                                        start: AppSpace.xs,
                                        bottom: AppSpace.xs,
                                      ),
                                      child: MapAttribution(),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (canRoute)
                          PositionedDirectional(
                            top: AppSpace.xs,
                            end: AppSpace.xs,
                            child: _ItineraryButton(
                              onPressed: () => _openMap(point),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ),
        if (point == null && canRoute) ...[
          const SizedBox(height: AppSpace.xs),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: _ItineraryButton(onPressed: () => _openItinerary(null)),
          ),
        ],
        if (widget.errorText != null) ...[
          const SizedBox(height: AppSpace.xs),
          Text(
            widget.errorText!,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: colors.clay),
          ),
        ],
      ],
    );
  }

  void _openMap(LatLng point) {
    final title = widget.title.trim().isNotEmpty
        ? widget.title.trim()
        : widget.address.trim();
    final address = widget.address.trim();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MapScreen(
          point: point,
          title: title,
          subtitle: address == title ? '' : address,
        ),
      ),
    );
  }

  Future<void> _openItinerary(LatLng? point) async {
    final l10n = AppLocalizations.of(context);
    var opened = false;
    try {
      opened = await launchUrl(
        itineraryUri(address: widget.address, point: point),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
    if (!opened && mounted) {
      showSbToast(context, l10n.mapOpenFailed, kind: SbToastKind.error);
    }
  }
}

class _ItineraryButton extends StatelessWidget {
  const _ItineraryButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Material(
      color: colors.ink.withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(AppRadius.chip),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpace.sm,
            vertical: AppSpace.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.directions_rounded, color: colors.brass, size: 18),
              const SizedBox(width: AppSpace.xs),
              Text(
                l10n.openItinerary,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: colors.bone),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
