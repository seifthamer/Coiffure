import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/user_profile.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/dio_client.dart';
import '../staff/staff_booking.dart';

class BookingsQuery {
  const BookingsQuery({
    required this.from,
    required this.to,
    this.locationId,
    this.employeeId,
    this.status,
  });

  final String from;
  final String to;
  final String? locationId;
  final String? employeeId;
  final String? status;

  @override
  bool operator ==(Object other) {
    return other is BookingsQuery &&
        other.from == from &&
        other.to == to &&
        other.locationId == locationId &&
        other.employeeId == employeeId &&
        other.status == status;
  }

  @override
  int get hashCode => Object.hash(from, to, locationId, employeeId, status);
}

class EmployeeRepository {
  EmployeeRepository(this._dio);

  final Dio _dio;

  Future<List<StaffBooking>> bookings(BookingsQuery query) {
    return _send(() async {
      final response = await _dio.get<dynamic>(
        '/api/me/bookings',
        queryParameters: {
          'from': query.from,
          'to': query.to,
          if (query.status != null) 'status': query.status,
        },
      );
      return _bookings(unwrapData(response));
    });
  }

  Future<StaffBooking> accept(String id) {
    return _send(() async {
      final response = await _dio.post<dynamic>('/api/me/bookings/$id/accept');
      return _one(unwrapData(response));
    });
  }

  Future<StaffBooking> setStatus(String id, String status) {
    return _send(() async {
      final response = await _dio.patch<dynamic>(
        '/api/me/bookings/$id/status',
        data: {'status': status},
      );
      return _one(unwrapData(response));
    });
  }

  Future<StaffBooking> walkIn({
    required String locationId,
    required List<String> serviceIds,
    required String date,
    required String startTime,
    required String name,
    String? phone,
    String? note,
  }) {
    return _send(() async {
      final response = await _dio.post<dynamic>(
        '/api/me/bookings',
        data: {
          'locationId': locationId,
          'serviceIds': serviceIds,
          'date': date,
          'startTime': startTime,
          'client': {
            'name': name,
            if (phone != null && phone.isNotEmpty) 'phone': phone,
          },
          if (note != null && note.isNotEmpty) 'note': note,
        },
      );
      return _one(unwrapData(response));
    });
  }

  Future<List<DayAvailability>> availability() {
    return _send(() async {
      final response = await _dio.get<dynamic>('/api/me/availability');
      return _days(unwrapData(response)['availability']);
    });
  }

  Future<List<DayAvailability>> saveAvailability({
    required String locationId,
    required List<Map<String, dynamic>> days,
  }) {
    return _send(() async {
      final response = await _dio.put<dynamic>(
        '/api/me/availability',
        data: {'locationId': locationId, 'days': days},
      );
      return _days(unwrapData(response)['availability']);
    });
  }

  Future<List<DayOff>> timeOff() {
    return _send(() async {
      final response = await _dio.get<dynamic>('/api/me/time-off');
      return _offs(unwrapData(response)['timeOff']);
    });
  }

  Future<DayOff> addTimeOff({required String date, String? note}) {
    return _send(() async {
      final response = await _dio.post<dynamic>(
        '/api/me/time-off',
        data: {'date': date, if (note != null && note.isNotEmpty) 'note': note},
      );
      final row = unwrapData(response)['timeOff'];
      if (row is! Map) throw const ApiException('INTERNAL');
      return DayOff.fromJson(Map<String, dynamic>.from(row));
    });
  }

  Future<void> deleteTimeOff(String id) {
    return _send(() async {
      await _dio.delete<dynamic>('/api/me/time-off/$id');
    });
  }

  Future<UserProfile> updateProfile({
    required String fullName,
    required String phone,
  }) {
    return _send(() async {
      final response = await _dio.patch<dynamic>(
        '/api/me/profile',
        data: {'fullName': fullName, 'phone': phone},
      );
      final user = unwrapData(response)['user'];
      if (user is! Map) throw const ApiException('INTERNAL');
      return UserProfile.fromJson(Map<String, dynamic>.from(user));
    });
  }

  List<StaffBooking> _bookings(Map<String, dynamic> data) {
    final rows = data['bookings'];
    if (rows is! List) return const [];
    return rows
        .whereType<Map>()
        .map((item) => StaffBooking.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  StaffBooking _one(Map<String, dynamic> data) {
    final booking = data['booking'];
    if (booking is! Map) throw const ApiException('INTERNAL');
    return StaffBooking.fromJson(Map<String, dynamic>.from(booking));
  }

  List<DayAvailability> _days(Object? raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map(
          (item) => DayAvailability.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  List<DayOff> _offs(Object? raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((item) => DayOff.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<T> _send<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      throw fromDio(error);
    }
  }
}

final employeeRepositoryProvider = Provider<EmployeeRepository>((ref) {
  return EmployeeRepository(ref.watch(dioProvider));
});

final myBookingsProvider = FutureProvider.autoDispose
    .family<List<StaffBooking>, BookingsQuery>((ref, query) {
      return ref.watch(employeeRepositoryProvider).bookings(query);
    });

final myAvailabilityProvider =
    FutureProvider.autoDispose<List<DayAvailability>>((ref) {
      return ref.watch(employeeRepositoryProvider).availability();
    });

final myTimeOffProvider = FutureProvider.autoDispose<List<DayOff>>((ref) {
  return ref.watch(employeeRepositoryProvider).timeOff();
});
