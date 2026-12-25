import '../../core/l10n/generated/app_localizations.dart';

class LocalizedName {
  const LocalizedName({required this.fr, required this.ar, required this.en});

  final String fr;
  final String ar;
  final String en;

  String forLanguage(String languageCode) {
    if (languageCode == 'ar' && ar.trim().isNotEmpty) return ar;
    if (languageCode == 'en' && en.trim().isNotEmpty) return en;
    return fr;
  }

  factory LocalizedName.fromJson(Object? json) {
    final map = json is Map ? Map<String, dynamic>.from(json) : const {};
    return LocalizedName(
      fr: '${map['fr'] ?? ''}',
      ar: '${map['ar'] ?? ''}',
      en: '${map['en'] ?? ''}',
    );
  }

  Map<String, dynamic> toJson() => {'fr': fr, 'ar': ar, 'en': en};
}

class ServiceOffer {
  const ServiceOffer({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.durationMin,
    this.description = const LocalizedName(fr: '', ar: '', en: ''),
    this.section = '',
    this.sortOrder = 0,
    this.priceFrom = false,
    this.unit = '',
    this.image = '',
    this.isActive = true,
  });

  final String id;
  final LocalizedName name;
  final LocalizedName description;
  final String category;
  final String section;
  final int sortOrder;
  final num price;
  final bool priceFrom;
  final String unit;
  final String image;
  final int durationMin;
  final bool isActive;

  factory ServiceOffer.fromJson(Map<String, dynamic> json) {
    return ServiceOffer(
      id: '${json['id']}',
      name: LocalizedName.fromJson(json['name']),
      description: LocalizedName.fromJson(json['description']),
      category: '${json['category'] ?? ''}',
      section: '${json['section'] ?? ''}',
      sortOrder: json['sortOrder'] is num ? (json['sortOrder'] as num).toInt() : 0,
      price: json['price'] is num ? json['price'] as num : 0,
      priceFrom: json['priceFrom'] == true,
      unit: '${json['unit'] ?? ''}',
      image: '${json['image'] ?? ''}',
      durationMin: json['durationMin'] is num
          ? (json['durationMin'] as num).toInt()
          : 0,
      isActive: json['isActive'] != false,
    );
  }
}

class Barber {
  const Barber({required this.id, required this.fullName, this.avatarUrl});

  final String id;
  final String fullName;
  final String? avatarUrl;

  factory Barber.fromJson(Map<String, dynamic> json) {
    final avatar = json['avatarUrl'];
    return Barber(
      id: '${json['id']}',
      fullName: '${json['fullName'] ?? ''}',
      avatarUrl: avatar is String && avatar.isNotEmpty ? avatar : null,
    );
  }
}

class SlotHint {
  const SlotHint({required this.date, required this.time});

  final String date;
  final String time;

  String get sortKey => '$date$time';
}

class BarberOption {
  const BarberOption({required this.barber, this.next});

  final Barber barber;
  final SlotHint? next;
}

class BookingPlace {
  const BookingPlace({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.phone,
  });

  final String id;
  final String name;
  final String address;
  final String city;
  final String phone;

  factory BookingPlace.fromJson(Object? json) {
    final map = json is Map ? Map<String, dynamic>.from(json) : const {};
    return BookingPlace(
      id: '${map['id'] ?? ''}',
      name: '${map['name'] ?? ''}',
      address: '${map['address'] ?? ''}',
      city: '${map['city'] ?? ''}',
      phone: '${map['phone'] ?? ''}',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'address': address,
    'city': city,
    'phone': phone,
  };
}

class ServiceSnapshot {
  const ServiceSnapshot({
    required this.name,
    required this.price,
    required this.durationMin,
  });

  final LocalizedName name;
  final num price;
  final int durationMin;

  factory ServiceSnapshot.fromJson(Map<String, dynamic> json) {
    return ServiceSnapshot(
      name: LocalizedName.fromJson(json['name']),
      price: json['price'] is num ? json['price'] as num : 0,
      durationMin: json['durationMin'] is num
          ? (json['durationMin'] as num).toInt()
          : 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name.toJson(),
    'price': price,
    'durationMin': durationMin,
  };
}

class ClientBooking {
  const ClientBooking({
    required this.id,
    required this.code,
    required this.location,
    required this.employeeName,
    required this.services,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.startAt,
    required this.endAt,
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
  });

  final String id;
  final String code;
  final BookingPlace location;
  final String employeeName;
  final List<ServiceSnapshot> services;
  final String date;
  final String startTime;
  final String endTime;
  final String startAt;
  final String endAt;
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

  bool get isUpcoming {
    if (status != 'confirmed') return false;
    final end = DateTime.tryParse(endAt);
    if (end == null) return false;
    return end.isAfter(DateTime.now());
  }

  factory ClientBooking.fromJson(Map<String, dynamic> json) {
    final client = json['client'];
    final clientMap = client is Map
        ? Map<String, dynamic>.from(client)
        : const <String, dynamic>{};
    final employee = json['employee'];
    final employeeMap = employee is Map
        ? Map<String, dynamic>.from(employee)
        : const <String, dynamic>{};
    final services = json['services'];
    return ClientBooking(
      id: '${json['id'] ?? ''}',
      code: '${json['code'] ?? ''}',
      location: BookingPlace.fromJson(json['location']),
      employeeName: '${employeeMap['fullName'] ?? ''}',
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
      endAt: '${json['endAt'] ?? ''}',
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
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'location': location.toJson(),
    'employee': {'fullName': employeeName},
    'services': services.map((service) => service.toJson()).toList(),
    'date': date,
    'startTime': startTime,
    'endTime': endTime,
    'startAt': startAt,
    'endAt': endAt,
    'totalPrice': totalPrice,
    'totalDurationMin': totalDurationMin,
    'client': {
      'name': clientName,
      'phone': clientPhone,
      'whatsapp': clientPhone,
      'address': address,
      'mapLink': mapLink,
      'facebook': facebook,
      'instagram': instagram,
    },
    'status': status,
    'note': note,
  };
}

String formatAmount(num price) {
  if (price == price.roundToDouble()) return price.toInt().toString();
  return price.toStringAsFixed(1);
}

String servicePriceLabel(AppLocalizations l10n, ServiceOffer service) {
  final amount = l10n.priceAmount(formatAmount(service.price));
  final base = service.priceFrom ? l10n.priceFrom(amount) : amount;
  if (service.unit == 'piece') return l10n.pricePerPiece(base);
  return base;
}

String initialsOf(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  String first(String value) {
    final iterator = value.runes.iterator;
    if (!iterator.moveNext()) return '';
    return String.fromCharCode(iterator.current).toUpperCase();
  }

  if (parts.length == 1) return first(parts.first);
  return '${first(parts.first)}${first(parts.last)}';
}
