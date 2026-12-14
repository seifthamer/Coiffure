import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/dio_client.dart';
import '../../core/utils/tunis_time.dart';
import 'models.dart';

class BookingRepository {
  BookingRepository(this._dio);

  final Dio _dio;

  Future<List<ServiceOffer>> fetchServices() {
    return _send(() async {
      final response = await _dio.get<dynamic>('/api/public/services');
      final services = unwrapData(response)['services'];
      if (services is! List) return const [];
      return services
          .whereType<Map>()
          .map((item) => ServiceOffer.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    });
  }

  Future<List<Barber>> fetchEmployees(String locationId) {
    return _send(() async {
      final response = await _dio.get<dynamic>(
        '/api/public/locations/$locationId/employees',
      );
      final employees = unwrapData(response)['employees'];
      if (employees is! List) return const [];
      return employees
          .whereType<Map>()
          .map((item) => Barber.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    });
  }

  Future<List<String>> fetchSlots({
    required String locationId,
    String? employeeId,
    required String date,
    required List<String> serviceIds,
  }) {
    return _send(() async {
      final response = await _dio.get<dynamic>(
        '/api/public/slots',
        queryParameters: {
          'locationId': locationId,
          if (employeeId != null && employeeId.isNotEmpty)
            'employeeId': employeeId,
          'date': date,
          'serviceIds': serviceIds.join(','),
        },
      );
      final slots = unwrapData(response)['slots'];
      if (slots is! List) return const [];
      return slots.map((slot) => '$slot').toList();
    });
  }

  Future<SlotHint?> nextSlot({
    required String locationId,
    required String employeeId,
    required List<String> serviceIds,
  }) async {
    final start = tunisToday();
    for (var offset = 0; offset < 14; offset += 1) {
      final date = isoDate(start.add(Duration(days: offset)));
      final slots = await fetchSlots(
        locationId: locationId,
        employeeId: employeeId,
        date: date,
        serviceIds: serviceIds,
      );
      if (slots.isNotEmpty) return SlotHint(date: date, time: slots.first);
    }
    return null;
  }

  Future<List<BarberOption>> fetchBarberOptions({
    required String locationId,
    required List<String> serviceIds,
  }) async {
    final employees = await fetchEmployees(locationId);
    final options = await Future.wait(
      employees.map((barber) async {
        final next = await nextSlot(
          locationId: locationId,
          employeeId: barber.id,
          serviceIds: serviceIds,
        );
        return BarberOption(barber: barber, next: next);
      }),
    );
    return options;
  }

  Future<ClientBooking> createBooking({
    required String locationId,
    required String employeeId,
    required List<String> serviceIds,
    required String date,
    required String startTime,
  }) {
    return _send(() async {
      final response = await _dio.post<dynamic>(
        '/api/public/bookings',
        data: {
          'locationId': locationId,
          'employeeId': employeeId,
          'serviceIds': serviceIds,
          'date': date,
          'startTime': startTime,
        },
      );
      return _booking(unwrapData(response));
    });
  }

  Future<ClientBooking> lookup({required String code, required String phone}) {
    return _send(() async {
      final response = await _dio.get<dynamic>(
        '/api/public/bookings/lookup',
        queryParameters: {'code': code, 'phone': phone},
      );
      return _booking(unwrapData(response));
    });
  }

  Future<ClientBooking> cancel({required String code, required String phone}) {
    return _send(() async {
      final response = await _dio.post<dynamic>(
        '/api/public/bookings/$code/cancel',
        data: {'phone': phone},
      );
      return _booking(unwrapData(response));
    });
  }

  ClientBooking _booking(Map<String, dynamic> data) {
    final booking = data['booking'];
    if (booking is! Map) throw const ApiException('INTERNAL');
    return ClientBooking.fromJson(Map<String, dynamic>.from(booking));
  }

  Future<T> _send<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      throw fromDio(error);
    }
  }
}

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository(ref.watch(dioProvider));
});

final servicesProvider = FutureProvider<List<ServiceOffer>>((ref) {
  return ref.watch(bookingRepositoryProvider).fetchServices();
});

class BarberQuery {
  const BarberQuery({required this.locationId, required this.serviceIds});

  final String locationId;
  final List<String> serviceIds;

  String get key => serviceIds.join(',');

  @override
  bool operator ==(Object other) {
    return other is BarberQuery &&
        other.locationId == locationId &&
        other.key == key;
  }

  @override
  int get hashCode => Object.hash(locationId, key);
}

class SlotQuery {
  const SlotQuery({
    required this.locationId,
    this.employeeId,
    required this.date,
    required this.serviceIds,
  });

  final String locationId;
  final String? employeeId;
  final String date;
  final List<String> serviceIds;

  String get key => serviceIds.join(',');

  @override
  bool operator ==(Object other) {
    return other is SlotQuery &&
        other.locationId == locationId &&
        other.employeeId == employeeId &&
        other.date == date &&
        other.key == key;
  }

  @override
  int get hashCode => Object.hash(locationId, employeeId, date, key);
}

final salonBarbersProvider = FutureProvider.autoDispose
    .family<List<Barber>, String>((ref, locationId) {
      return ref.watch(bookingRepositoryProvider).fetchEmployees(locationId);
    });

final barberOptionsProvider = FutureProvider.autoDispose
    .family<List<BarberOption>, BarberQuery>((ref, query) {
      return ref
          .watch(bookingRepositoryProvider)
          .fetchBarberOptions(
            locationId: query.locationId,
            serviceIds: query.serviceIds,
          );
    });

final slotsProvider = FutureProvider.autoDispose
    .family<List<String>, SlotQuery>((ref, query) {
      return ref
          .watch(bookingRepositoryProvider)
          .fetchSlots(
            locationId: query.locationId,
            employeeId: query.employeeId,
            date: query.date,
            serviceIds: query.serviceIds,
          );
    });
