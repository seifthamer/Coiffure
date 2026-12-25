import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http_parser/http_parser.dart';

import '../../core/models/salon.dart';
import '../../core/models/user_profile.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/dio_client.dart';
import '../client_booking/models.dart';
import '../employee/employee_repository.dart';
import '../staff/staff_booking.dart';

class DayStat {
  const DayStat({
    required this.date,
    required this.count,
    required this.revenue,
  });

  final String date;
  final int count;
  final num revenue;

  factory DayStat.fromJson(Map<String, dynamic> json) {
    return DayStat(
      date: '${json['date']}',
      count: json['count'] is num ? (json['count'] as num).toInt() : 0,
      revenue: json['revenue'] is num ? json['revenue'] as num : 0,
    );
  }
}

class SalonStat {
  const SalonStat({
    required this.id,
    required this.name,
    required this.city,
    required this.bookings,
    required this.revenue,
  });

  final String id;
  final String name;
  final String city;
  final int bookings;
  final num revenue;

  factory SalonStat.fromJson(Map<String, dynamic> json) {
    return SalonStat(
      id: '${json['id']}',
      name: '${json['name'] ?? ''}',
      city: '${json['city'] ?? ''}',
      bookings: json['bookings'] is num ? (json['bookings'] as num).toInt() : 0,
      revenue: json['revenue'] is num ? json['revenue'] as num : 0,
    );
  }
}

class DashboardStats {
  const DashboardStats({
    required this.todayCount,
    required this.todayRevenue,
    required this.pendingEmployees,
    required this.locations,
    required this.days,
  });

  final int todayCount;
  final num todayRevenue;
  final int pendingEmployees;
  final List<SalonStat> locations;
  final List<DayStat> days;

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    List<T> read<T>(Object? raw, T Function(Map<String, dynamic>) map) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((item) => map(Map<String, dynamic>.from(item)))
          .toList();
    }

    return DashboardStats(
      todayCount: json['todayCount'] is num
          ? (json['todayCount'] as num).toInt()
          : 0,
      todayRevenue: json['todayRevenue'] is num
          ? json['todayRevenue'] as num
          : 0,
      pendingEmployees: json['pendingEmployees'] is num
          ? (json['pendingEmployees'] as num).toInt()
          : 0,
      locations: read(json['locations'], SalonStat.fromJson),
      days: read(json['days'], DayStat.fromJson),
    );
  }
}

class EmployeeDetail {
  const EmployeeDetail({
    required this.employee,
    required this.availability,
    required this.bookings,
  });

  final UserProfile employee;
  final List<DayAvailability> availability;
  final List<StaffBooking> bookings;
}

class AdminRepository {
  AdminRepository(this._dio);

  final Dio _dio;

  Future<WalletReport> wallet({required String range, String? date}) =>
      _send(() async {
    final response = await _dio.get<dynamic>(
      '/api/admin/wallet',
      queryParameters: {
        'range': range,
        'date': ?date,
      },
    );
    final wallet = unwrapData(response)['wallet'];
    if (wallet is! Map) throw const ApiException('INTERNAL');
    return WalletReport.fromJson(Map<String, dynamic>.from(wallet));
  });

  Future<DashboardStats> stats() => _send(() async {
    final response = await _dio.get<dynamic>('/api/admin/stats');
    final stats = unwrapData(response)['stats'];
    if (stats is! Map) throw const ApiException('INTERNAL');
    return DashboardStats.fromJson(Map<String, dynamic>.from(stats));
  });

  Future<List<UserProfile>> employees(String status) => _send(() async {
    final response = await _dio.get<dynamic>(
      '/api/admin/employees',
      queryParameters: {'status': status},
    );
    final rows = unwrapData(response)['employees'];
    if (rows is! List) return const [];
    return rows
        .whereType<Map>()
        .map((item) => UserProfile.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  });

  Future<UserProfile> createEmployee({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) => _send(() async {
    final response = await _dio.post<dynamic>(
      '/api/admin/employees',
      data: {
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'password': password,
      },
    );
    final employee = unwrapData(response)['employee'];
    if (employee is! Map) throw const ApiException('INTERNAL');
    return UserProfile.fromJson(Map<String, dynamic>.from(employee));
  });

  Future<List<SalonClient>> clients() => _send(() async {
    final response = await _dio.get<dynamic>('/api/admin/clients');
    final rows = unwrapData(response)['clients'];
    if (rows is! List) return const [];
    return rows
        .whereType<Map>()
        .map((item) => SalonClient.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  });

  Future<SalonClient> createClient({
    required String fullName,
    required String phone,
    String profession = '',
  }) => _send(() async {
    final response = await _dio.post<dynamic>(
      '/api/admin/clients',
      data: _clientBody(fullName, phone, profession),
    );
    return _readClient(response);
  });

  Future<SalonClient> updateClient(
    String id, {
    required String fullName,
    required String phone,
    String profession = '',
  }) => _send(() async {
    final response = await _dio.patch<dynamic>(
      '/api/admin/clients/$id',
      data: _clientBody(fullName, phone, profession),
    );
    return _readClient(response);
  });

  Future<void> deleteClient(String id) => _send(() async {
    await _dio.delete<dynamic>('/api/admin/clients/$id');
  });

  Future<UserProfile> updateEmployee(
    String id, {
    String? status,
    List<String>? locationIds,
    String? fullName,
    String? email,
    String? phone,
    String? password,
  }) => _send(() async {
    final response = await _dio.patch<dynamic>(
      '/api/admin/employees/$id',
      data: {
        'status': ?status,
        'locationIds': ?locationIds,
        'fullName': ?fullName,
        'email': ?email,
        'phone': ?phone,
        'password': ?password,
      },
    );
    final employee = unwrapData(response)['employee'];
    if (employee is! Map) throw const ApiException('INTERNAL');
    return UserProfile.fromJson(Map<String, dynamic>.from(employee));
  });

  Future<void> deleteEmployee(String id) => _send(() async {
    await _dio.delete<dynamic>('/api/admin/employees/$id');
  });

  Future<EmployeeDetail> employee(String id) => _send(() async {
    final response = await _dio.get<dynamic>('/api/admin/employees/$id');
    final data = unwrapData(response);
    final employee = data['employee'];
    if (employee is! Map) throw const ApiException('INTERNAL');
    final availability = data['availability'];
    final bookings = data['bookings'];
    return EmployeeDetail(
      employee: UserProfile.fromJson(Map<String, dynamic>.from(employee)),
      availability: availability is List
          ? availability
                .whereType<Map>()
                .map(
                  (item) =>
                      DayAvailability.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : const [],
      bookings: bookings is List
          ? bookings
                .whereType<Map>()
                .map(
                  (item) =>
                      StaffBooking.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : const [],
    );
  });

  Future<List<StaffBooking>> bookings(BookingsQuery query) => _send(() async {
    final response = await _dio.get<dynamic>(
      '/api/admin/bookings',
      queryParameters: {
        'from': query.from,
        'to': query.to,
        if (query.locationId != null) 'locationId': query.locationId,
        if (query.employeeId != null) 'employeeId': query.employeeId,
        if (query.status != null) 'status': query.status,
      },
    );
    final rows = unwrapData(response)['bookings'];
    if (rows is! List) return const [];
    return rows
        .whereType<Map>()
        .map((item) => StaffBooking.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  });

  Future<StaffBooking> createBooking({
    required String locationId,
    required String employeeId,
    required List<String> serviceIds,
    required String date,
    required String startTime,
    required String name,
    required String phone,
  }) => _send(() async {
    final response = await _dio.post<dynamic>(
      '/api/admin/bookings',
      data: {
        'locationId': locationId,
        'employeeId': employeeId,
        'serviceIds': serviceIds,
        'date': date,
        'startTime': startTime,
        'client': {'name': name, 'phone': phone},
      },
    );
    final booking = unwrapData(response)['booking'];
    if (booking is! Map) throw const ApiException('INTERNAL');
    return StaffBooking.fromJson(Map<String, dynamic>.from(booking));
  });

  Future<StaffBooking> updateBooking(
    String id, {
    String? employeeId,
    String? date,
    String? startTime,
    String? status,
  }) => _send(() async {
    final response = await _dio.patch<dynamic>(
      '/api/admin/bookings/$id',
      data: {
        'employeeId': ?employeeId,
        'date': ?date,
        'startTime': ?startTime,
        'status': ?status,
      },
    );
    final booking = unwrapData(response)['booking'];
    if (booking is! Map) throw const ApiException('INTERNAL');
    return StaffBooking.fromJson(Map<String, dynamic>.from(booking));
  });

  Future<AdminCatalog> services() => _send(() async {
    final response = await _dio.get<dynamic>('/api/admin/services');
    final data = unwrapData(response);
    final rows = data['services'];
    final hidden = data['hiddenCategories'];
    return AdminCatalog(
      services: rows is! List
          ? const []
          : rows
                .whereType<Map>()
                .map(
                  (item) =>
                      ServiceOffer.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList(),
      hiddenCategories: hidden is! List
          ? const {}
          : hidden.map((item) => '$item').toSet(),
    );
  });

  Future<ServiceOffer> saveService(Map<String, dynamic> body, {String? id}) =>
      _send(() async {
        final response = id == null
            ? await _dio.post<dynamic>('/api/admin/services', data: body)
            : await _dio.put<dynamic>('/api/admin/services/$id', data: body);
        final service = unwrapData(response)['service'];
        if (service is! Map) throw const ApiException('INTERNAL');
        return ServiceOffer.fromJson(Map<String, dynamic>.from(service));
      });

  Future<ServiceOffer> uploadServicePhoto(String id, Uint8List bytes) =>
      _send(() async {
        final response = await _dio.post<dynamic>(
          '/api/admin/services/$id/photo',
          data: FormData.fromMap({
            'file': MultipartFile.fromBytes(
              bytes,
              filename: 'photo.jpg',
              contentType: MediaType('image', 'jpeg'),
            ),
          }),
          options: Options(
            sendTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
          ),
        );
        final service = unwrapData(response)['service'];
        if (service is! Map) throw const ApiException('INTERNAL');
        return ServiceOffer.fromJson(Map<String, dynamic>.from(service));
      });

  Future<void> deleteService(String id) => _send(() async {
    await _dio.delete<dynamic>('/api/admin/services/$id');
  });

  Future<void> deleteCategory(String category) => _send(() async {
    await _dio.delete<dynamic>('/api/admin/categories/$category');
  });

  Future<List<Salon>> locations() => _send(() async {
    final response = await _dio.get<dynamic>('/api/admin/locations');
    final rows = unwrapData(response)['locations'];
    if (rows is! List) return const [];
    return rows
        .whereType<Map>()
        .map((item) => Salon.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  });

  Future<Salon> updateLocation(String id, Map<String, dynamic> body) =>
      _send(() async {
        final response = await _dio.put<dynamic>(
          '/api/admin/locations/$id',
          data: body,
        );
        final location = unwrapData(response)['location'];
        if (location is! Map) throw const ApiException('INTERNAL');
        return Salon.fromJson(Map<String, dynamic>.from(location));
      });

  Map<String, dynamic> _clientBody(
    String fullName,
    String phone,
    String profession,
  ) {
    return {
      'fullName': fullName,
      'phone': phone,
      if (profession.trim().isNotEmpty) 'profession': profession.trim(),
    };
  }

  SalonClient _readClient(Response<dynamic> response) {
    final client = unwrapData(response)['client'];
    if (client is! Map) throw const ApiException('INTERNAL');
    return SalonClient.fromJson(Map<String, dynamic>.from(client));
  }

  Future<T> _send<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      throw fromDio(error);
    }
  }
}

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository(ref.watch(dioProvider));
});

final dashboardProvider = FutureProvider.autoDispose<DashboardStats>((ref) {
  return ref.watch(adminRepositoryProvider).stats();
});

typedef WalletQuery = ({String range, String? date});

final walletProvider =
    FutureProvider.autoDispose.family<WalletReport, WalletQuery>((ref, query) {
  return ref.watch(adminRepositoryProvider).wallet(
    range: query.range,
    date: query.date,
  );
});

class AdminCatalog {
  const AdminCatalog({
    required this.services,
    required this.hiddenCategories,
  });

  final List<ServiceOffer> services;
  final Set<String> hiddenCategories;
}

final adminServicesProvider = FutureProvider.autoDispose<AdminCatalog>((ref) {
  return ref.watch(adminRepositoryProvider).services();
});

final adminLocationsProvider = FutureProvider.autoDispose<List<Salon>>((ref) {
  return ref.watch(adminRepositoryProvider).locations();
});

final adminBookingsProvider = FutureProvider.autoDispose
    .family<List<StaffBooking>, BookingsQuery>((ref, query) {
      return ref.watch(adminRepositoryProvider).bookings(query);
    });

final teamProvider = FutureProvider.autoDispose
    .family<List<UserProfile>, String>((ref, status) {
      return ref.watch(adminRepositoryProvider).employees(status);
    });

class WalletShare {
  const WalletShare({
    required this.id,
    required this.name,
    required this.city,
    required this.visits,
    required this.amount,
  });

  final String id;
  final String name;
  final String city;
  final int visits;
  final num amount;

  factory WalletShare.fromJson(Map<String, dynamic> json) {
    return WalletShare(
      id: '${json['id'] ?? ''}',
      name: '${json['name'] ?? ''}',
      city: '${json['city'] ?? ''}',
      visits: json['visits'] is num ? (json['visits'] as num).toInt() : 0,
      amount: json['amount'] is num ? json['amount'] as num : 0,
    );
  }
}

class WalletEntry {
  const WalletEntry({
    required this.id,
    required this.date,
    required this.startTime,
    required this.clientName,
    required this.clientPhone,
    required this.locationName,
    required this.employeeName,
    required this.amount,
    required this.services,
  });

  final String id;
  final String date;
  final String startTime;
  final String clientName;
  final String clientPhone;
  final String locationName;
  final String employeeName;
  final num amount;
  final List<LocalizedName> services;

  String get clientLabel =>
      clientName.trim().isNotEmpty ? clientName : clientPhone;

  factory WalletEntry.fromJson(Map<String, dynamic> json) {
    final services = json['services'];
    return WalletEntry(
      id: '${json['id'] ?? ''}',
      date: '${json['date'] ?? ''}',
      startTime: '${json['startTime'] ?? ''}',
      clientName: '${json['clientName'] ?? ''}',
      clientPhone: '${json['clientPhone'] ?? ''}',
      locationName: '${json['locationName'] ?? ''}',
      employeeName: '${json['employeeName'] ?? ''}',
      amount: json['amount'] is num ? json['amount'] as num : 0,
      services: services is List
          ? services
                .whereType<Map>()
                .map(
                  (item) =>
                      LocalizedName.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : const [],
    );
  }
}

class WalletReport {
  const WalletReport({
    required this.range,
    required this.from,
    required this.to,
    required this.total,
    required this.visits,
    required this.salons,
    required this.barbers,
    required this.entries,
  });

  final String range;
  final String from;
  final String to;
  final num total;
  final int visits;
  final List<WalletShare> salons;
  final List<WalletShare> barbers;
  final List<WalletEntry> entries;

  factory WalletReport.fromJson(Map<String, dynamic> json) {
    List<T> read<T>(Object? raw, T Function(Map<String, dynamic>) map) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((item) => map(Map<String, dynamic>.from(item)))
          .toList();
    }

    return WalletReport(
      range: '${json['range'] ?? ''}',
      from: '${json['from'] ?? ''}',
      to: '${json['to'] ?? ''}',
      total: json['total'] is num ? json['total'] as num : 0,
      visits: json['visits'] is num ? (json['visits'] as num).toInt() : 0,
      salons: read(json['salons'], WalletShare.fromJson),
      barbers: read(json['barbers'], WalletShare.fromJson),
      entries: read(json['entries'], WalletEntry.fromJson),
    );
  }
}

class SalonClient {
  const SalonClient({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.profession,
    this.avatarUrl,
    this.lastVisit,
    this.createdAt,
  });

  final String id;
  final String fullName;
  final String phone;
  final String profession;
  final String? avatarUrl;
  final String? lastVisit;
  final DateTime? createdAt;

  factory SalonClient.fromJson(Map<String, dynamic> json) {
    final visit = json['lastVisit'];
    final avatar = json['avatarUrl'];
    return SalonClient(
      id: '${json['id']}',
      fullName: '${json['fullName'] ?? ''}',
      phone: '${json['phone'] ?? ''}',
      profession: '${json['profession'] ?? ''}',
      avatarUrl: avatar is String && avatar.isNotEmpty ? avatar : null,
      lastVisit: visit is String && visit.isNotEmpty ? visit : null,
      createdAt: DateTime.tryParse('${json['createdAt'] ?? ''}'),
    );
  }

  static int byRecent(SalonClient a, SalonClient b) {
    final byVisit = (b.lastVisit ?? '').compareTo(a.lastVisit ?? '');
    if (byVisit != 0) return byVisit;
    final aCreated = a.createdAt?.millisecondsSinceEpoch ?? 0;
    final bCreated = b.createdAt?.millisecondsSinceEpoch ?? 0;
    return bCreated.compareTo(aCreated);
  }
}

final clientsProvider = FutureProvider.autoDispose<List<SalonClient>>((ref) {
  return ref.watch(adminRepositoryProvider).clients();
});
