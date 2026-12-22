import 'package:hostel_meal/core/json.dart';

class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    required this.createdAt,
    this.emailVerified = true,
  });

  final int id;
  final String name;
  final String? email;
  final String? phone;
  final DateTime createdAt;

  /// A missing value (older server) counts as verified.
  final bool emailVerified;

  factory UserProfile.fromJson(Json json) => UserProfile(
    id: readInt(json['id']),
    name: readString(json['name']),
    email: readStringOrNull(json['email']),
    phone: readStringOrNull(json['phone']),
    createdAt: readTimestamp(json['createdAt']),
    emailVerified: readBool(json['emailVerified'], fallback: true),
  );
}

class Membership {
  const Membership({
    required this.hostelId,
    required this.hostelName,
    required this.role,
    required this.isActive,
    required this.joinedAt,
  });

  final int hostelId;
  final String hostelName;
  final String role;
  final bool isActive;
  final DateTime joinedAt;

  bool get isAdmin => role == 'admin';

  factory Membership.fromJson(Json json) => Membership(
    hostelId: readInt(json['hostelId']),
    hostelName: readString(json['hostelName']),
    role: readString(json['role']),
    isActive: readBool(json['isActive']),
    joinedAt: readDate(json['joinedAt']),
  );
}

/// `GET /api/auth/me`
class Me {
  const Me({required this.user, required this.memberships});

  final UserProfile user;
  final List<Membership> memberships;

  factory Me.fromJson(Json json) => Me(
    user: UserProfile.fromJson(Map<String, dynamic>.from(json['user'] as Map)),
    memberships: readList(json['memberships'], Membership.fromJson),
  );
}

/// `POST /api/auth/login` and `/register`
class AuthResponse {
  const AuthResponse({required this.accessToken, required this.expiresAt, required this.user});

  final String accessToken;
  final DateTime expiresAt; // UTC
  final UserProfile user;

  factory AuthResponse.fromJson(Json json) => AuthResponse(
    accessToken: readString(json['accessToken']),
    expiresAt: readTimestamp(json['expiresAt']),
    user: UserProfile.fromJson(Map<String, dynamic>.from(json['user'] as Map)),
  );
}
