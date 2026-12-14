class UserProfile {
  const UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    this.address = '',
    this.mapLink = '',
    required this.role,
    required this.status,
    required this.locationIds,
    this.avatarUrl,
    this.createdAt,
    this.onDuty = false,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final String mapLink;
  final String role;
  final String status;
  final List<String> locationIds;
  final String? avatarUrl;
  final DateTime? createdAt;
  final bool onDuty;

  bool get isActive => status == 'active';

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final locations = json['locationIds'];
    return UserProfile(
      id: '${json['id']}',
      fullName: '${json['fullName'] ?? ''}',
      email: '${json['email'] ?? ''}',
      phone: '${json['phone'] ?? ''}',
      address: '${json['address'] ?? ''}',
      mapLink: '${json['mapLink'] ?? ''}',
      role: '${json['role'] ?? ''}',
      status: '${json['status'] ?? ''}',
      locationIds: locations is List
          ? locations.map((item) => '$item').toList()
          : const [],
      avatarUrl: json['avatarUrl'] as String?,
      createdAt: DateTime.tryParse('${json['createdAt'] ?? ''}'),
      onDuty: json['onDuty'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'address': address,
      'mapLink': mapLink,
      'role': role,
      'status': status,
      'locationIds': locationIds,
      'avatarUrl': avatarUrl,
      'createdAt': createdAt?.toIso8601String(),
      'onDuty': onDuty,
    };
  }
}

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final int expiresIn;
  final UserProfile user;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final user = json['user'];
    if (user is! Map) {
      throw const FormatException('Missing user');
    }
    return AuthSession(
      accessToken: '${json['accessToken']}',
      refreshToken: '${json['refreshToken']}',
      expiresIn: json['expiresIn'] is num
          ? (json['expiresIn'] as num).toInt()
          : 900,
      user: UserProfile.fromJson(Map<String, dynamic>.from(user)),
    );
  }
}
