import '../client_booking/models.dart';
import '../employee/availability_rules.dart';

class StaffBooking {
  const StaffBooking({
    required this.id,
    required this.code,
    required this.locationId,
    required this.locationName,
    required this.employeeId,
    required this.employeeName,
    required this.serviceIds,
    required this.services,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.startAt,
    required this.totalPrice,
    required this.totalDurationMin,
    required this.clientName,
    required this.clientPhone,
    this.address = '',
    this.mapLink = '',
    this.facebook = '',
    this.instagram = '',
    required this.status,
    required this.note,
    this.source = 'app',
  });

  final String id;
  final String code;
  final String locationId;
  final String locationName;
  final String employeeId;
  final String employeeName;
  final List<String> serviceIds;
  final List<ServiceSnapshot> services;
  final String date;
  final String startTime;
  final String endTime;
  final String startAt;
  final num totalPrice;
  final int totalDurationMin;
  final String clientName;
  final String clientPhone;
  final String address;
  final String mapLink;
  final String facebook;
  final String instagram;
  final String status;
  final String note;

  /// `app` for bookings a client made in the app, `walk_in` otherwise.
  final String source;

  bool get isOpen => employeeId.isEmpty;

  String get clientLabel =>
      clientName.trim().isNotEmpty ? clientName : clientPhone;

  bool get isUpcoming {
    if (status != 'confirmed') return false;
    final start = DateTime.tryParse(startAt);
    if (start == null) return false;
    return start.isAfter(DateTime.now());
  }

  factory StaffBooking.fromJson(Map<String, dynamic> json) {
    final location = json['location'];
    final locationMap = location is Map
        ? Map<String, dynamic>.from(location)
        : const <String, dynamic>{};
    final employee = json['employee'];
    final employeeMap = employee is Map
        ? Map<String, dynamic>.from(employee)
        : const <String, dynamic>{};
    final client = json['client'];
    final clientMap = client is Map
        ? Map<String, dynamic>.from(client)
        : const <String, dynamic>{};
    final services = json['services'];
    return StaffBooking(
      id: '${json['id']}',
      code: '${json['code'] ?? ''}',
      locationId: '${locationMap['id'] ?? ''}',
      locationName: '${locationMap['name'] ?? ''}',
      employeeId: '${employeeMap['id'] ?? ''}',
      employeeName: '${employeeMap['fullName'] ?? ''}',
      serviceIds: json['serviceIds'] is List
          ? (json['serviceIds'] as List).map((item) => '$item').toList()
          : const [],
      services: services is List
          ? services
                .whereType<Map>()
                .map(
                  (item) =>
                      ServiceSnapshot.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : const [],
      date: '${json['date'] ?? ''}',
      startTime: '${json['startTime'] ?? ''}',
      endTime: '${json['endTime'] ?? ''}',
      startAt: '${json['startAt'] ?? ''}',
      totalPrice: json['totalPrice'] is num ? json['totalPrice'] as num : 0,
      totalDurationMin: json['totalDurationMin'] is num
          ? (json['totalDurationMin'] as num).toInt()
          : 0,
      clientName: '${clientMap['name'] ?? ''}',
      clientPhone: '${clientMap['whatsapp'] ?? clientMap['phone'] ?? ''}',
      address: '${clientMap['address'] ?? ''}',
      mapLink: '${clientMap['mapLink'] ?? ''}',
      facebook: '${clientMap['facebook'] ?? ''}',
      instagram: '${clientMap['instagram'] ?? ''}',
      status: '${json['status'] ?? ''}',
      note: '${json['note'] ?? ''}',
      source: '${json['source'] ?? 'app'}',
    );
  }
}

class DayAvailability {
  const DayAvailability({
    required this.locationId,
    required this.weekday,
    required this.ranges,
  });

  final String locationId;
  final int weekday;
  final List<TimeRange> ranges;

  factory DayAvailability.fromJson(Map<String, dynamic> json) {
    final ranges = json['ranges'];
    return DayAvailability(
      locationId: '${json['locationId']}',
      weekday: json['weekday'] is num ? (json['weekday'] as num).toInt() : 0,
      ranges: ranges is List
          ? ranges
                .whereType<Map>()
                .map(
                  (item) => TimeRange.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : const [],
    );
  }
}

class DayOff {
  const DayOff({required this.id, required this.date, required this.note});

  final String id;
  final String date;
  final String note;

  factory DayOff.fromJson(Map<String, dynamic> json) {
    return DayOff(
      id: '${json['id']}',
      date: '${json['date'] ?? ''}',
      note: '${json['note'] ?? ''}',
    );
  }
}
