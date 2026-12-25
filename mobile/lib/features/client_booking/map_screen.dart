import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadow.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/sb_button.dart';
import '../../core/widgets/sb_toast.dart';
import 'map_tools.dart';
import 'place_search.dart';

/// A place chosen on [MapScreen] when it is opened to pick an address.
class MapSelection {
  const MapSelection({required this.label, required this.point});

  final String label;
  final LatLng point;
}

/// Tunis, used when a picker opens before a place is known.
const tunisiaCenter = LatLng(36.8065, 10.1815);

/// Public OpenStreetMap servers block app clients, and CARTO stamps tiles
/// unless an API key is set. Esri's street service returns the map image.
const streetTileUrl =
    'https://server.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/{z}/{y}/{x}';

const satelliteTileUrl =
    'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';

class StreetTileLayer extends StatelessWidget {
  const StreetTileLayer({this.style = MapStyle.street, super.key});

  final MapStyle style;

  @override
  Widget build(BuildContext context) {
    final satellite = style == MapStyle.satellite;
    return TileLayer(
      key: ValueKey(style),
      urlTemplate: satellite ? satelliteTileUrl : streetTileUrl,
      userAgentPackageName: 'tn.superbarber.superBarber',
      maxNativeZoom: 19,
    );
  }
}

class MapAttribution extends StatelessWidget {
  const MapAttribution({this.satellite = false, super.key});

  final bool satellite;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpace.xs,
          vertical: AppSpace.xs,
        ),
        child: Text(
          satellite ? l10n.mapCreditSatellite : l10n.mapCredit,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    );
  }
}

Marker placeMarker(LatLng point, Color color) {
  return Marker(
    point: point,
    width: 42,
    height: 42,
    alignment: Alignment.bottomCenter,
    child: Icon(Icons.location_on_rounded, color: color, size: 42),
  );
}

class MapScreen extends StatefulWidget {
  const MapScreen({
    required this.point,
    required this.title,
    this.subtitle = '',
    this.selecting = false,
    this.chosen = false,
    super.key,
  });

  final LatLng point;
  final String title;
  final String subtitle;

  /// When true, confirming pops a [MapSelection] instead of only showing directions.
  final bool selecting;

  /// True when [point] already belongs to a real place.
  final bool chosen;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _map = MapController();
  final _search = TextEditingController();
  Timer? _debounce;
  var _hits = const <PlaceHit>[];
  var _searching = false;
  var _miss = false;
  var _ready = false;
  var _locating = false;
  var _style = MapStyle.street;
  var _pinToken = 0;
  LatLng? _me;
  late LatLng _point;
  late String _title;
  late String _subtitle;
  late bool _chosen;

  @override
  void initState() {
    super.initState();
    _point = widget.point;
    _title = widget.title;
    _subtitle = widget.subtitle;
    _chosen = widget.chosen;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    _map.dispose();
    super.dispose();
  }

  void _onQuery(String value) {
    _debounce?.cancel();
    final query = value.trim();
    if (query.length < 3) {
      setState(() {
        _hits = const [];
        _searching = false;
        _miss = false;
      });
      return;
    }
    setState(() {
      _searching = true;
      _miss = false;
    });
    _debounce = Timer(const Duration(milliseconds: 450), () => _run(query));
  }

  Future<void> _run(String query) async {
    final language = Localizations.localeOf(context).languageCode;
    try {
      final hits = await searchPlaces(query, language);
      if (!mounted || _search.text.trim() != query) return;
      setState(() {
        _hits = hits;
        _searching = false;
        _miss = hits.isEmpty;
      });
    } catch (_) {
      if (!mounted || _search.text.trim() != query) return;
      setState(() {
        _hits = const [];
        _searching = false;
        _miss = true;
      });
    }
  }

  void _choose(PlaceHit hit) {
    FocusScope.of(context).unfocus();
    final parts = hit.label.split(',');
    final title = parts.first.trim();
    final rest = parts.skip(1).join(',').trim();
    setState(() {
      _point = hit.point;
      _title = title;
      _subtitle = rest;
      _hits = const [];
      _miss = false;
      _chosen = true;
      _search.clear();
    });
    _focus(hit.point);
  }

  void _clear() {
    _debounce?.cancel();
    _search.clear();
    setState(() {
      _hits = const [];
      _searching = false;
      _miss = false;
    });
  }

  void _focus(LatLng point, {double zoom = 15}) {
    if (!_ready) return;
    final current = _map.camera.zoom;
    _map.move(point, current < zoom ? zoom : current);
  }

  void _zoom(double delta) {
    if (!_ready) return;
    final next = (_map.camera.zoom + delta).clamp(4.0, 19.0);
    _map.move(_map.camera.center, next);
  }

  Future<void> _dropPin(LatLng point) async {
    final token = ++_pinToken;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _point = point;
      _chosen = true;
      _title = l10n.mapLookingUp;
      _subtitle = '';
      _hits = const [];
      _miss = false;
    });
    _focus(point);
    final language = Localizations.localeOf(context).languageCode;
    try {
      final hit = await reversePlace(point, language);
      if (!mounted || token != _pinToken) return;
      _applyLabel(hit?.label ?? pointLabel(point));
    } catch (_) {
      if (!mounted || token != _pinToken) return;
      _applyLabel(pointLabel(point));
    }
  }

  void _applyLabel(String label) {
    final parts = label.split(',');
    final title = parts.first.trim();
    final rest = parts.skip(1).join(',').trim();
    setState(() {
      _title = title.isEmpty ? label : title;
      _subtitle = rest;
    });
  }

  Future<void> _myPosition() async {
    if (_locating) return;
    setState(() => _locating = true);
    final point = await readMyPosition(context);
    if (!mounted) return;
    setState(() => _locating = false);
    if (point == null) return;
    setState(() => _me = point);
    _focus(point, zoom: 16);
    if (widget.selecting) await _dropPin(point);
  }

  Future<void> _chooseStyle() async {
    final next = await pickMapStyle(context, _style);
    if (next == null || !mounted) return;
    setState(() => _style = next);
  }

  Future<void> _directions() async {
    final l10n = AppLocalizations.of(context);
    final address = _subtitle.isNotEmpty ? _subtitle : _title;
    var opened = false;
    try {
      opened = await launchUrl(
        itineraryUri(address: address, point: _point),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
    if (!opened && mounted) {
      showSbToast(context, l10n.mapOpenFailed, kind: SbToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: _point,
              initialZoom: 15,
              minZoom: 4,
              maxZoom: 19,
              onTap: widget.selecting ? (_, point) => _dropPin(point) : null,
              onMapReady: () {
                _ready = true;
                _map.move(_point, 15);
              },
            ),
            children: [
              StreetTileLayer(style: _style),
              MarkerLayer(
                markers: [
                  if (_me != null) _meMarker(_me!, colors.moss, colors.surface),
                  placeMarker(_point, colors.brass),
                ],
              ),
            ],
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpace.sm,
                AppSpace.xs,
                AppSpace.sm,
                0,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppLayout.contentMax,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          _RoundControl(child: BackButton(color: colors.text)),
                          const SizedBox(width: AppSpace.xs),
                          Expanded(
                            child: _SearchField(
                              controller: _search,
                              hint: l10n.mapSearchHint,
                              onChanged: _onQuery,
                              onClear: _search.text.isEmpty ? null : _clear,
                            ),
                          ),
                        ],
                      ),
                      if (_searching) ...[
                        const SizedBox(height: AppSpace.xs),
                        const LinearProgressIndicator(minHeight: 2),
                      ],
                      if (_hits.isNotEmpty || _miss) ...[
                        const SizedBox(height: AppSpace.xs),
                        _SearchResults(
                          hits: _hits,
                          empty: _miss ? l10n.mapNoResults : null,
                          onChoose: _choose,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: const AlignmentDirectional(1, -0.15),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpace.sm),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _RoundControl(
                      child: IconButton(
                        tooltip: l10n.mapStyleTitle,
                        onPressed: _chooseStyle,
                        icon: Icon(
                          _style == MapStyle.satellite
                              ? Icons.satellite_alt_rounded
                              : Icons.layers_rounded,
                          color: colors.text,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.xs),
                    _RoundControl(
                      child: IconButton(
                        tooltip: l10n.mapZoomIn,
                        onPressed: () => _zoom(1),
                        icon: Icon(Icons.add_rounded, color: colors.text),
                      ),
                    ),
                    const SizedBox(height: AppSpace.xs),
                    _RoundControl(
                      child: IconButton(
                        tooltip: l10n.mapZoomOut,
                        onPressed: () => _zoom(-1),
                        icon: Icon(Icons.remove_rounded, color: colors.text),
                      ),
                    ),
                    const SizedBox(height: AppSpace.xs),
                    _RoundControl(
                      child: IconButton(
                        tooltip: l10n.mapMyPosition,
                        onPressed: _locating ? null : _myPosition,
                        icon: _locating
                            ? SizedBox.square(
                                dimension: AppType.body,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: colors.brass,
                                ),
                              )
                            : Icon(
                                Icons.my_location_rounded,
                                color: _me == null ? colors.text : colors.brass,
                              ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.xs),
                    _RoundControl(
                      child: IconButton(
                        tooltip: l10n.mapRecenter,
                        onPressed: () => _focus(_point),
                        icon: Icon(
                          Icons.filter_center_focus_rounded,
                          color: colors.text,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppLayout.contentMax,
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(AppSpace.sm),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.selecting) ...[
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: _HintChip(label: l10n.mapTapHint),
                        ),
                        const SizedBox(height: AppSpace.xs),
                      ],
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: MapAttribution(
                          satellite: _style == MapStyle.satellite,
                        ),
                      ),
                      const SizedBox(height: AppSpace.xs),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.card),
                          boxShadow: AppShadow.card(colors, dark: dark),
                        ),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.all(AppSpace.sm),
                          child: Row(
                            children: [
                              Icon(
                                Icons.location_on_rounded,
                                color: colors.brass,
                                size: AppType.display,
                              ),
                              const SizedBox(width: AppSpace.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleLarge,
                                    ),
                                    if (_subtitle.isNotEmpty) ...[
                                      const SizedBox(height: AppSpace.xs),
                                      Text(
                                        _subtitle,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodyMedium,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (!widget.selecting) ...[
                                const SizedBox(width: AppSpace.sm),
                                _DirectionsButton(onPressed: _directions),
                              ],
                            ],
                          ),
                        ),
                      ),
                      if (widget.selecting) ...[
                        const SizedBox(height: AppSpace.sm),
                        SbButton(
                          label: l10n.useThisPlace,
                          onPressed: _chosen ? _confirm : null,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirm() {
    final label = [
      _title.trim(),
      _subtitle.trim(),
    ].where((part) => part.isNotEmpty).join(', ');
    Navigator.of(
      context,
    ).pop(MapSelection(label: label.isEmpty ? _title : label, point: _point));
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.hint,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(AppRadius.chip);
    final border = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide.none,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppShadow.card(colors, dark: dark),
      ),
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        textCapitalization: TextCapitalization.sentences,
        style: Theme.of(context).textTheme.bodyLarge,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: colors.surface,
          prefixIcon: Icon(Icons.search_rounded, color: colors.brass),
          suffixIcon: onClear == null
              ? null
              : IconButton(
                  onPressed: onClear,
                  icon: Icon(Icons.close_rounded, color: colors.text),
                ),
          contentPadding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpace.sm,
          ),
          constraints: const BoxConstraints(minHeight: AppLayout.minTarget),
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: BorderSide(color: colors.brass, width: 1.5),
          ),
          hintStyle: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({
    required this.hits,
    required this.onChoose,
    this.empty,
  });

  final List<PlaceHit> hits;
  final ValueChanged<PlaceHit> onChoose;
  final String? empty;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.28;
    final radius = BorderRadius.circular(AppRadius.control);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppShadow.card(colors, dark: dark),
      ),
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(borderRadius: radius),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: hits.isEmpty
              ? Padding(
                  padding: const EdgeInsetsDirectional.all(AppSpace.sm),
                  child: Text(
                    empty ?? '',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: hits.length,
                  separatorBuilder: (_, _) =>
                      Divider(height: 1, color: colors.mist),
                  itemBuilder: (context, index) {
                    final hit = hits[index];
                    return InkWell(
                      onTap: () => onChoose(hit),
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
                    );
                  },
                ),
        ),
      ),
    );
  }
}

Marker _meMarker(LatLng point, Color fill, Color ring) {
  return Marker(
    point: point,
    width: 22,
    height: 22,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(color: ring, width: 3),
      ),
    ),
  );
}

class _HintChip extends StatelessWidget {
  const _HintChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpace.sm,
          vertical: AppSpace.xs,
        ),
        child: Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    );
  }
}

class _RoundControl extends StatelessWidget {
  const _RoundControl({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        shape: BoxShape.circle,
        boxShadow: AppShadow.card(colors, dark: dark),
      ),
      child: child,
    );
  }
}

class _DirectionsButton extends StatelessWidget {
  const _DirectionsButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(AppRadius.chip),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppLayout.minTarget),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpace.sm,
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
                  ).textTheme.labelLarge?.copyWith(color: colors.text),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
