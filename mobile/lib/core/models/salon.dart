class OpeningHour {
  const OpeningHour({
    required this.day,
    required this.open,
    required this.close,
    required this.closed,
  });

  final int day;
  final String open;
  final String close;
  final bool closed;

  factory OpeningHour.fromJson(Map<String, dynamic> json) {
    return OpeningHour(
      day: json['day'] is num ? (json['day'] as num).toInt() : 0,
      open: '${json['open'] ?? ''}',
      close: '${json['close'] ?? ''}',
      closed: json['closed'] == true,
    );
  }
}

class Salon {
  const Salon({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.phone,
    this.whatsapp = '',
    this.mapLink = '',
    this.facebook = '',
    this.instagram = '',
    this.tiktok = '',
    required this.openingHours,
    required this.isActive,
  });

  final String id;
  final String name;
  final String address;
  final String city;
  final String phone;
  final String whatsapp;
  final String mapLink;
  final String facebook;
  final String instagram;
  final String tiktok;
  final List<OpeningHour> openingHours;
  final bool isActive;

  factory Salon.fromJson(Map<String, dynamic> json) {
    final hours = json['openingHours'];
    return Salon(
      id: '${json['id']}',
      name: '${json['name'] ?? ''}',
      address: '${json['address'] ?? ''}',
      city: '${json['city'] ?? ''}',
      phone: '${json['phone'] ?? ''}',
      whatsapp: '${json['whatsapp'] ?? ''}',
      mapLink: '${json['mapLink'] ?? ''}',
      facebook: '${json['facebook'] ?? ''}',
      instagram: '${json['instagram'] ?? ''}',
      tiktok: '${json['tiktok'] ?? ''}',
      isActive: json['isActive'] != false,
      openingHours: hours is List
          ? hours
                .whereType<Map>()
                .map(
                  (hour) =>
                      OpeningHour.fromJson(Map<String, dynamic>.from(hour)),
                )
                .toList()
          : const [],
    );
  }
}
