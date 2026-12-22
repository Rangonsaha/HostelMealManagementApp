import 'package:intl/intl.dart';
import 'package:hostel_meal/core/dhaka_clock.dart';
import 'package:hostel_meal/core/l10n.dart';

// Formatters follow the language on screen: Bangla shows Bangla digits and month names.
// They are cached per language because building one is not free.
bool get _bangla => Intl.defaultLocale?.startsWith('bn') ?? false;

/// Number symbols for Bangla are built into intl.
String get _numberLocale => _bangla ? 'bn' : 'en_US';

/// Bangla month and day names are loaded with the app's localizations; until then, English.
String get _dateLocale {
  if (!_bangla) return 'en_US';
  try {
    return DateFormat.localeExists('bn') ? 'bn' : 'en_US';
  } catch (_) {
    return 'en_US';
  }
}

final Map<String, NumberFormat> _numbers = {};
final Map<String, DateFormat> _dates = {};

NumberFormat _number(String pattern) =>
    _numbers.putIfAbsent('$_numberLocale|$pattern', () => NumberFormat(pattern, _numberLocale));
DateFormat _dateFormat(String pattern) =>
    _dates.putIfAbsent('$_dateLocale|$pattern', () => DateFormat(pattern, _dateLocale));

NumberFormat get _money => _number('#,##0.00');
NumberFormat get _qty => _number('#,##0.##');
DateFormat get _date => _dateFormat('d MMM yyyy');
DateFormat get _dateTime => _dateFormat('d MMM yyyy, h:mm a');
DateFormat get _month => _dateFormat('MMMM yyyy');

/// A whole number in the current language's digits: `12` / `১২`.
String formatCount(num n) => _number('#,##0').format(n);

/// `৳1,250.00`
String formatMoney(double amount) => '৳${_money.format(amount)}';

/// `2`, `1.5`, `0.25`
String formatQuantity(double quantity) => _qty.format(quantity);

/// `10 Dec 2026`
String formatDate(DateTime date) => _date.format(date);

/// A UTC instant shown in Dhaka time: `10 Dec 2026, 4:23 PM`
String formatTimestamp(DateTime instantUtc) => _dateTime.format(DhakaClock.toDhaka(instantUtc));

/// `December 2026`
String formatMonth(int year, int month) => _month.format(DateTime(year, month));

String capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// `Wed` / `বুধ`
String formatWeekday(DateTime date) => _dateFormat('EEE').format(date);

/// `৳1,250.00` split for display, so the whole and fractional parts can be sized differently.
/// The amount is shown without a sign; callers decide how to present direction.
({String symbol, String whole, String fraction}) moneyParts(double amount) {
  final s = _money.format(amount.abs());
  final dot = s.lastIndexOf('.');
  return (symbol: '৳', whole: s.substring(0, dot), fraction: s.substring(dot));
}

/// `+৳1,000.00` / `−৳500.00` (true minus sign) / `৳0.00`.
String formatSignedMoney(double amount) {
  if (amount.abs() < 0.005) return formatMoney(0);
  return '${amount > 0 ? '+' : '−'}${formatMoney(amount.abs())}';
}

DateFormat get _dayMonth => _dateFormat('d MMM');

/// `10 Dec`
String formatDayMonth(DateTime date) => _dayMonth.format(date);

/// `Today`, `Yesterday`, `Tomorrow`, otherwise `Wed, 10 Dec` (or `10 Dec 2025` outside this year).
String formatRelativeDay(DateTime date, DateTime today) {
  final d = DateTime(date.year, date.month, date.day);
  final diff = d.difference(today).inDays;
  final l = currentL10n();
  if (diff == 0) return l.today;
  if (diff == -1) return l.yesterday;
  if (diff == 1) return l.tomorrow;
  if (d.year != today.year) return _date.format(d);
  return _dateFormat('EEE, d MMM').format(d);
}
