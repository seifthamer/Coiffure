import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

final _places = Dio(
  BaseOptions(
    baseUrl: 'https://nominatim.openstreetmap.org',
    connectTimeout: const Duration(seconds: 8),
    receiveTimeout: const Duration(seconds: 8),
    headers: {
      'User-Agent': 'SuperBarber/1.0 (booking app)',
      'Accept': 'application/json',
    },
  ),
);

class PlaceHit {
  const PlaceHit({required this.label, required this.point});

  final String label;
  final LatLng point;
}

Future<List<PlaceHit>> searchPlaces(String query, String language) async {
  final response = await _places.get<dynamic>(
    '/search',
    queryParameters: {
      'format': 'jsonv2',
      'limit': '5',
      'q': query,
      'countrycodes': 'tn',
      'accept-language': language,
    },
  );
  final rows = response.data;
  if (rows is! List) return const [];
  final hits = <PlaceHit>[];
  for (final row in rows) {
    if (row is! Map) continue;
    final lat = double.tryParse('${row['lat']}');
    final lng = double.tryParse('${row['lon']}');
    final label = '${row['display_name'] ?? ''}'.trim();
    if (lat == null || lng == null || label.isEmpty) continue;
    hits.add(PlaceHit(label: label, point: LatLng(lat, lng)));
  }
  return hits;
}

Future<PlaceHit?> reversePlace(LatLng point, String language) async {
  final response = await _places.get<dynamic>(
    '/reverse',
    queryParameters: {
      'format': 'jsonv2',
      'lat': point.latitude.toString(),
      'lon': point.longitude.toString(),
      'zoom': '18',
      'accept-language': language,
    },
  );
  final row = response.data;
  if (row is! Map) return null;
  final label = '${row['display_name'] ?? ''}'.trim();
  if (label.isEmpty) return null;
  return PlaceHit(label: label, point: point);
}

String pointLabel(LatLng point) {
  final lat = point.latitude.toStringAsFixed(5);
  final lng = point.longitude.toStringAsFixed(5);
  return '$lat, $lng';
}

LatLng? pointFromMapLink(String link) {
  final uri = Uri.tryParse(link.trim());
  if (uri == null) return null;
  final raw =
      uri.queryParameters['q'] ??
      uri.queryParameters['query'] ??
      uri.queryParameters['ll'] ??
      uri.queryParameters['daddr'] ??
      '';
  final fromQuery = pairFromText(raw);
  if (fromQuery != null) return fromQuery;
  return pairFromText(uri.toString());
}

String googleMapsLink(LatLng point) {
  return 'https://maps.google.com/?q=${point.latitude},${point.longitude}';
}

Uri itineraryUri({required String address, LatLng? point}) {
  final destination = point == null
      ? address.trim()
      : '${point.latitude},${point.longitude}';
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    return Uri.https('maps.apple.com', '/', {
      if (destination.isNotEmpty) 'daddr': destination,
    });
  }
  return Uri.https('www.google.com', '/maps/dir/', {
    'api': '1',
    if (destination.isNotEmpty) 'destination': destination,
  });
}

String placeQuery(String link, String address) {
  final uri = Uri.tryParse(link.trim());
  final q = uri?.queryParameters['q'] ?? uri?.queryParameters['query'] ?? '';
  if (q.trim().isNotEmpty && pairFromText(q) == null) return q.trim();
  return address.trim();
}

LatLng? pairFromText(String raw) {
  final match = RegExp(
    r'(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)',
  ).firstMatch(raw);
  if (match == null) return null;
  final lat = double.tryParse(match.group(1)!);
  final lng = double.tryParse(match.group(2)!);
  if (lat == null || lng == null) return null;
  if (lat.abs() > 90 || lng.abs() > 180) return null;
  return LatLng(lat, lng);
}
