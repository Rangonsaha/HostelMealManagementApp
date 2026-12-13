/// Defensive JSON readers.
///
/// The API's OpenAPI document types numbers as `number | string`, so every
/// numeric reader accepts both a JSON number and a numeric string.
library;

typedef Json = Map<String, dynamic>;

double readDouble(Object? value, {double fallback = 0}) {
  if (value == null) return fallback;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim()) ?? fallback;
  return fallback;
}

double? readDoubleOrNull(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim());
  return null;
}

int readInt(Object? value, {int fallback = 0}) {
  if (value == null) return fallback;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? fallback;
  return fallback;
}

int? readIntOrNull(Object? value) => value == null ? null : readInt(value);

bool readBool(Object? value, {bool fallback = false}) {
  if (value is bool) return value;
  if (value is String) return value.toLowerCase() == 'true';
  return fallback;
}

String readString(Object? value, {String fallback = ''}) => value == null ? fallback : value.toString();

String? readStringOrNull(Object? value) => value?.toString();

/// Parses a `yyyy-MM-dd` calendar date into a date-only [DateTime] (local, midnight).
DateTime readDate(Object? value) {
  final s = readString(value);
  final parts = s.split('T').first.split('-');
  if (parts.length != 3) throw FormatException('Invalid date: $s');
  return DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
}

DateTime? readDateOrNull(Object? value) => value == null ? null : readDate(value);

/// Parses an ISO-8601 timestamp (the API sends a +06:00 offset). Returned in UTC.
DateTime readTimestamp(Object? value) => DateTime.parse(readString(value)).toUtc();

DateTime? readTimestampOrNull(Object? value) => value == null ? null : readTimestamp(value);

List<T> readList<T>(Object? value, T Function(Json json) parse) {
  if (value is! List) return <T>[];
  return value.whereType<Map>().map((e) => parse(Map<String, dynamic>.from(e))).toList();
}

List<String> readStringList(Object? value) => value is List ? value.map((e) => e.toString()).toList() : <String>[];

/// Formats a date-only value as `yyyy-MM-dd` for the API.
String formatApiDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
