import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http_parser/http_parser.dart';

import '../../core/models/salon.dart';
import '../../core/models/user_profile.dart';
import '../../core/network/dio_client.dart';

class AuthRepository {
  AuthRepository(this._dio);

  final Dio _dio;

  Future<UserProfile> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String address,
    required String mapLink,
    List<String> locationIds = const [],
  }) {
    return _send(() async {
      final response = await _dio.post<dynamic>(
        '/api/auth/register',
        data: {
          'fullName': fullName,
          'email': email,
          'phone': phone,
          'password': password,
          'address': address,
          'mapLink': mapLink,
          'locationIds': locationIds,
        },
      );
      return UserProfile.fromJson(_asUser(unwrapData(response)));
    });
  }

  Future<AuthSession> registerClient({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) {
    return _send(() async {
      final response = await _dio.post<dynamic>(
        '/api/auth/client',
        data: {
          'fullName': fullName,
          'email': email,
          'phone': phone,
          'password': password,
        },
      );
      return AuthSession.fromJson(unwrapData(response));
    });
  }

  Future<AuthSession> login({required String email, required String password}) {
    return _send(() async {
      final response = await _dio.post<dynamic>(
        '/api/auth/login',
        data: {'email': email, 'password': password},
      );
      return AuthSession.fromJson(unwrapData(response));
    });
  }

  Future<AuthSession> signInWithGoogle(String idToken) {
    return _send(() async {
      final response = await _dio.post<dynamic>(
        '/api/auth/google',
        data: {'idToken': idToken},
      );
      return AuthSession.fromJson(unwrapData(response));
    });
  }

  Future<AuthSession> signInWithApple({
    required String identityToken,
    String? fullName,
  }) {
    return _send(() async {
      final response = await _dio.post<dynamic>(
        '/api/auth/apple',
        data: {
          'identityToken': identityToken,
          if (fullName != null && fullName.isNotEmpty) 'fullName': fullName,
        },
      );
      return AuthSession.fromJson(unwrapData(response));
    });
  }

  Future<void> logout(String refreshToken) {
    return _send(() async {
      await _dio.post<dynamic>(
        '/api/auth/logout',
        data: {'refreshToken': refreshToken},
      );
    });
  }

  Future<UserProfile> uploadAvatar(Uint8List bytes) {
    return _send(() async {
      final response = await _dio.post<dynamic>(
        '/api/auth/avatar',
        data: FormData.fromMap({
          'file': MultipartFile.fromBytes(
            bytes,
            filename: 'avatar.jpg',
            contentType: MediaType('image', 'jpeg'),
          ),
        }),
        options: Options(
          sendTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );
      return UserProfile.fromJson(_asUser(unwrapData(response)));
    });
  }

  Future<UserProfile> me() {
    return _send(() async {
      final response = await _dio.get<dynamic>('/api/auth/me');
      return UserProfile.fromJson(_asUser(unwrapData(response)));
    });
  }

  Future<List<Salon>> fetchSalons() {
    return _send(() async {
      final response = await _dio.get<dynamic>('/api/public/locations');
      final data = unwrapData(response);
      final locations = data['locations'];
      if (locations is! List) return const [];
      return locations
          .whereType<Map>()
          .map((item) => Salon.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    });
  }

  Map<String, dynamic> _asUser(Map<String, dynamic> data) {
    final user = data['user'];
    if (user is! Map) throw const FormatException('Missing user');
    return Map<String, dynamic>.from(user);
  }

  Future<T> _send<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      throw fromDio(error);
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(dioProvider));
});

final salonsProvider = FutureProvider<List<Salon>>((ref) {
  return ref.watch(authRepositoryProvider).fetchSalons();
});
