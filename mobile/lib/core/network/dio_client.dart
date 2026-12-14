import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_profile.dart';
import '../storage/token_storage.dart';
import 'api_exception.dart';

/// API host from `--dart-define=API_URL`. Debug builds fall back to the
/// Android emulator alias or loopback. Release builds have no fallback.
const bool isDemoBuild = String.fromEnvironment('APP_ENV') == 'demo';

String? resolveApiBaseUrl() {
  const fromEnv = String.fromEnvironment('API_URL');
  if (fromEnv.isNotEmpty) return fromEnv;
  if (!kDebugMode) return null;
  if (!kIsWeb && Platform.isAndroid) return 'http://10.0.2.2:4000';
  // return 'http://127.0.0.1:4000';
  return 'http://localhost:4000';
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences is provided at startup');
});

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage(
    const FlutterSecureStorage(),
    ref.watch(sharedPreferencesProvider),
  );
});

class SessionEvents {
  void Function()? onExpired;
}

final sessionEventsProvider = Provider<SessionEvents>((ref) => SessionEvents());

final dioProvider = Provider<Dio>((ref) {
  final baseUrl = resolveApiBaseUrl();
  if (baseUrl == null) {
    throw StateError('API_URL is required when the app is not in debug mode');
  }
  final options = BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
    headers: {
      'Accept': 'application/json',
      if (baseUrl.contains('ngrok')) 'ngrok-skip-browser-warning': 'true',
    },
  );
  final dio = Dio(options);
  final refreshDio = Dio(options);
  dio.interceptors.add(
    AuthInterceptor(
      dio: dio,
      refreshDio: refreshDio,
      storage: ref.watch(tokenStorageProvider),
      onSessionEnd: () => ref.read(sessionEventsProvider).onExpired?.call(),
    ),
  );
  ref.onDispose(dio.close);
  ref.onDispose(refreshDio.close);
  return dio;
});

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.dio,
    required this.refreshDio,
    required this.storage,
    required this.onSessionEnd,
  });

  final Dio dio;
  final Dio refreshDio;
  final TokenStorage storage;
  final void Function() onSessionEnd;
  Future<AuthSession>? _refreshing;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final base = options.baseUrl.isNotEmpty
        ? options.baseUrl
        : dio.options.baseUrl;
    if (base.contains('ngrok')) {
      options.headers['ngrok-skip-browser-warning'] = 'true';
    }
    if (!_skipsAuth(options.path)) {
      final token = await storage.readAccess();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final status = err.response?.statusCode;
    final path = err.requestOptions.path;
    final retried = err.requestOptions.extra['retried'] == true;
    if (status != 401 || retried || _skipsAuth(path)) {
      handler.next(err);
      return;
    }

    try {
      final session = await _rotate();
      final request = err.requestOptions;
      request.extra['retried'] = true;
      request.headers['Authorization'] = 'Bearer ${session.accessToken}';
      final response = await dio.fetch<dynamic>(request);
      handler.resolve(response);
    } catch (_) {
      await storage.clear();
      onSessionEnd();
      handler.next(err);
    }
  }

  Future<AuthSession> _rotate() {
    final existing = _refreshing;
    if (existing != null) return existing;
    final future = _rotateOnce();
    _refreshing = future;
    return future.whenComplete(() => _refreshing = null);
  }

  Future<AuthSession> _rotateOnce() async {
    final refresh = await storage.readRefresh();
    if (refresh == null || refresh.isEmpty) {
      throw const ApiException('UNAUTHORIZED');
    }
    final response = await refreshDio.post<dynamic>(
      '/api/auth/refresh',
      data: {'refreshToken': refresh},
    );
    final session = AuthSession.fromJson(unwrapData(response));
    await storage.saveSession(session);
    return session;
  }

  bool _skipsAuth(String path) {
    final createsBooking = RegExp(r'/api/public/bookings/?$').hasMatch(path);
    return path.contains('/api/auth/login') ||
        path.contains('/api/auth/register') ||
        path.contains('/api/auth/refresh') ||
        (path.contains('/api/public/') && !createsBooking);
  }
}

Map<String, dynamic> unwrapData(Response<dynamic> response) {
  final body = _asMap(response.data);
  if (body['ok'] != true) {
    throw ApiException(_errorCode(body), status: response.statusCode);
  }
  return _asMap(body['data']);
}

ApiException fromDio(DioException error) {
  if (error.type == DioExceptionType.connectionError ||
      error.type == DioExceptionType.connectionTimeout ||
      error.type == DioExceptionType.receiveTimeout ||
      error.type == DioExceptionType.sendTimeout) {
    return const ApiException('NETWORK');
  }
  final data = error.response?.data;
  if (data is Map) {
    return ApiException(
      _errorCode(Map<String, dynamic>.from(data)),
      status: error.response?.statusCode,
    );
  }
  return ApiException('INTERNAL', status: error.response?.statusCode);
}

String _errorCode(Map<String, dynamic> body) {
  final error = body['error'];
  if (error is Map && error['code'] is String) return error['code'] as String;
  return 'INTERNAL';
}

Map<String, dynamic> _asMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  throw const ApiException('INTERNAL');
}
