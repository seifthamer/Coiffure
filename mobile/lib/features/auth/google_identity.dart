import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/network/dio_client.dart';

/// Optional override. When empty, the app reads the web client id from the API.
const googleWebClientIdOverride = String.fromEnvironment(
  'GOOGLE_SERVER_CLIENT_ID',
);

/// Thrown when the Google account picker cannot produce a usable ID token.
class GoogleSignInException implements Exception {
  const GoogleSignInException({this.unconfigured = false});

  final bool unconfigured;
}

GoogleSignIn? _google;

/// Asks Google for an ID token whose audience is the web client id, then
/// returns that token for the API to verify. This does not use Firebase.
Future<String?> requestGoogleIdToken(Dio dio) async {
  final clientId = await _webClientId(dio);
  if (clientId.isEmpty) {
    throw const GoogleSignInException(unconfigured: true);
  }
  final google = GoogleSignIn(
    scopes: const ['email', 'profile'],
    clientId: kIsWeb ? clientId : null,
    serverClientId: kIsWeb ? null : clientId,
  );
  _google = google;
  try {
    final account = await google.signIn();
    if (account == null) return null;
    final token = (await account.authentication).idToken;
    if (token == null || token.isEmpty) {
      throw const GoogleSignInException(unconfigured: true);
    }
    return token;
  } on PlatformException catch (error) {
    final detail = '${error.code} ${error.message ?? ''}';
    if (detail.contains('canceled') || detail.contains('12501')) return null;
    if (detail.contains('ApiException: 10') ||
        detail.contains('DEVELOPER_ERROR')) {
      throw const GoogleSignInException(unconfigured: true);
    }
    throw const GoogleSignInException();
  }
}

Future<void> signOutGoogle() async {
  final google = _google;
  if (google == null) return;
  try {
    await google.signOut();
  } catch (_) {}
}

Future<String> _webClientId(Dio dio) async {
  if (googleWebClientIdOverride.isNotEmpty) return googleWebClientIdOverride;
  try {
    final response = await dio.get<dynamic>('/api/auth/google/config');
    final data = unwrapData(response);
    return (data['clientId'] as String? ?? '').trim();
  } on DioException catch (error) {
    final failure = fromDio(error);
    if (failure.status == 404 || failure.code == 'SOCIAL_UNAVAILABLE') {
      throw const GoogleSignInException(unconfigured: true);
    }
    throw failure;
  }
}
