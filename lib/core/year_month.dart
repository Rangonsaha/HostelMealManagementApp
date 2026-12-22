import 'package:hostel_meal/core/dhaka_clock.dart';
import 'package:hostel_meal/core/format.dart';

/// A calendar month, used for month pickers and monthly reports.
class YearMonth {
  const YearMonth(this.year, this.month);

  factory YearMonth.current([DhakaClock? clock]) {
    final t = (clock ?? DhakaClock()).today();
    return YearMonth(t.year, t.month);
  }

  final int year;
  final int month;

  DateTime get first => DateTime(year, month, 1);
  DateTime get last => DateTime(year, month + 1, 0);

  YearMonth get previous => month == 1 ? YearMonth(year - 1, 12) : YearMonth(year, month - 1);
  YearMonth get next => month == 12 ? YearMonth(year + 1, 1) : YearMonth(year, month + 1);

  bool isAfter(YearMonth other) => year > other.year || (year == other.year && month > other.month);

  String get label => formatMonth(year, month);

  @override
  bool operator ==(Object other) => other is YearMonth && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => '$year-${month.toString().padLeft(2, '0')}';
}
