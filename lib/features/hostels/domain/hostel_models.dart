import 'package:hostel_meal/core/json.dart';
import 'package:hostel_meal/core/l10n.dart';

/// `GET /api/hostels` row: a hostel where the caller is an active member.
class HostelSummary {
  const HostelSummary({required this.id, required this.name, required this.role});

  final int id;
  final String name;
  final String role;

  bool get isAdmin => role == 'admin';

  factory HostelSummary.fromJson(Json json) =>
      HostelSummary(id: readInt(json['id']), name: readString(json['name']), role: readString(json['role']));
}

/// `GET /api/hostels/{id}`
class HostelDetail {
  const HostelDetail({
    required this.id,
    required this.name,
    this.address,
    this.phone,
    required this.fixedMealEnabled,
    required this.fixedMealQuantity,
    required this.createdAt,
    required this.yourRole,
    this.mealTypeIds = const [],
  });

  final int id;
  final String name;
  final String? address;
  final String? phone;
  final bool fixedMealEnabled;
  final double fixedMealQuantity;
  final DateTime createdAt;
  final String yourRole;

  /// Meal type ids the hostel serves, declared at creation. Empty (an older API) means every active meal type.
  final List<int> mealTypeIds;

  bool get isAdmin => yourRole == 'admin';

  factory HostelDetail.fromJson(Json json) => HostelDetail(
    id: readInt(json['id']),
    name: readString(json['name']),
    address: readStringOrNull(json['address']),
    phone: readStringOrNull(json['phone']),
    fixedMealEnabled: readBool(json['fixedMealEnabled']),
    fixedMealQuantity: readDouble(json['fixedMealQuantity']),
    createdAt: readTimestamp(json['createdAt']),
    yourRole: readString(json['yourRole']),
    mealTypeIds: json['mealTypeIds'] is List ? [for (final v in json['mealTypeIds'] as List) readInt(v)] : const [],
  );
}

/// `POST /api/hostels/join`
class JoinResult {
  const JoinResult({required this.hostelId, required this.hostelName, required this.role, required this.joinedAt});

  final int hostelId;
  final String hostelName;
  final String role;
  final DateTime joinedAt;

  factory JoinResult.fromJson(Json json) => JoinResult(
    hostelId: readInt(json['hostelId']),
    hostelName: readString(json['hostelName']),
    role: readString(json['role']),
    joinedAt: readDate(json['joinedAt']),
  );
}

/// `GET /api/hostels/{id}/members` row. Admins get contact details and fixed-meal
/// settings; members get only names and roles, so those fields are optional.
class HostelMember {
  const HostelMember({
    required this.userId,
    required this.name,
    required this.role,
    required this.isActive,
    this.email,
    this.phone,
    this.joinedAt,
    this.fixedMealQuantity,
    this.fixedMealTypeId,
  });

  final int userId;
  final String name;
  final String role;
  final bool isActive;
  final String? email;
  final String? phone;
  final DateTime? joinedAt;
  final double? fixedMealQuantity;
  final int? fixedMealTypeId;

  bool get isAdmin => role == 'admin';

  factory HostelMember.fromJson(Json json) => HostelMember(
    userId: readInt(json['userId']),
    name: readString(json['name'] ?? json['userName']),
    role: readString(json['role']),
    isActive: json.containsKey('isActive') ? readBool(json['isActive']) : true,
    email: readStringOrNull(json['email']),
    phone: readStringOrNull(json['phone']),
    joinedAt: readDateOrNull(json['joinedAt']),
    fixedMealQuantity: readDoubleOrNull(json['fixedMealQuantity']),
    fixedMealTypeId: readIntOrNull(json['fixedMealTypeId']),
  );
}

/// `GET /api/hostels/{id}/join-codes` row. The code itself is never returned.
class JoinCode {
  const JoinCode({
    required this.id,
    this.label,
    required this.maxUses,
    required this.useCount,
    required this.expiresAt,
    required this.createdAt,
    this.revokedAt,
    required this.status,
  });

  final int id;
  final String? label;
  final int maxUses;
  final int useCount;
  final DateTime expiresAt;
  final DateTime createdAt;
  final DateTime? revokedAt;

  /// active, used_up, expired or revoked
  final String status;

  bool get isActive => status == 'active';

  String get statusLabel {
    final l = currentL10n();
    return switch (status) {
      'used_up' => l.codeUsedUp,
      'expired' => l.codeExpired,
      'revoked' => l.codeRevoked,
      _ => l.codeActive,
    };
  }

  factory JoinCode.fromJson(Json json) => JoinCode(
    id: readInt(json['id']),
    label: readStringOrNull(json['label']),
    maxUses: readInt(json['maxUses']),
    useCount: readInt(json['useCount']),
    expiresAt: readTimestamp(json['expiresAt']),
    createdAt: readTimestamp(json['createdAt']),
    revokedAt: readTimestampOrNull(json['revokedAt']),
    status: readString(json['status']),
  );
}

/// `POST /api/hostels/{id}/join-codes`: the only time the plaintext code is ever available.
class JoinCodeCreated {
  const JoinCodeCreated({
    required this.id,
    required this.code,
    this.label,
    required this.maxUses,
    required this.expiresAt,
  });

  final int id;
  final String code;
  final String? label;
  final int maxUses;
  final DateTime expiresAt;

  factory JoinCodeCreated.fromJson(Json json) => JoinCodeCreated(
    id: readInt(json['id']),
    code: readString(json['code']),
    label: readStringOrNull(json['label']),
    maxUses: readInt(json['maxUses']),
    expiresAt: readTimestamp(json['expiresAt']),
  );
}
