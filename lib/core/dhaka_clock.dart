/// The business time zone is Asia/Dhaka (UTC+6, no daylight saving).
///
/// "Today" must mean today in Dhaka whatever time zone the phone is set to,
/// because the API validates dates against Dhaka's calendar.
class DhakaClock {
  DhakaClock({DateTime Function()? nowUtc}) : _nowUtc = nowUtc ?? (() => DateTime.now().toUtc());

  static const Duration offset = Duration(hours: 6);

  final DateTime Function() _nowUtc;

  /// Current wall-clock time in Dhaka, as a [DateTime] whose fields read as Dhaka time.
  DateTime now() {
    final d = _nowUtc().toUtc().add(offset);
    return DateTime(d.year, d.month, d.day, d.hour, d.minute, d.second);
  }

  /// Today's calendar date in Dhaka (midnight, date-only).
  DateTime today() {
    final n = now();
    return DateTime(n.year, n.month, n.day);
  }

  /// First and last day of the current Dhaka month.
  (DateTime first, DateTime last) currentMonth() {
    final t = today();
    return (DateTime(t.year, t.month, 1), DateTime(t.year, t.month + 1, 0));
  }

  /// Converts a UTC instant to Dhaka wall-clock time for display.
  static DateTime toDhaka(DateTime instant) {
    final d = instant.toUtc().add(offset);
    return DateTime(d.year, d.month, d.day, d.hour, d.minute, d.second);
  }
}
