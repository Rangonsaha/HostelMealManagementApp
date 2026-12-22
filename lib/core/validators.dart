/// Form validation that mirrors the API's rules, so most mistakes are caught before a request.
library;
import 'package:hostel_meal/core/l10n.dart';
final RegExp _decimal2 = RegExp(r'^\d+(\.\d{1,2})?$');

/// Parses a user-typed decimal ("1,250.5" → 1250.5). Returns null when invalid.
double? parseDecimal(String? input) {
  final s = asciiDigits((input ?? '').trim()).replaceAll(',', '');
  if (!_decimal2.hasMatch(s)) return null;
  return double.tryParse(s);
}

/// Money: 0.01 – 9,999,999,999.99, at most 2 decimals.
String? validateAmount(String? input) {
  final l = currentL10n();
  final s = asciiDigits((input ?? '').trim()).replaceAll(',', '');
  if (s.isEmpty) return l.vEnterAmount;
  if (!_decimal2.hasMatch(s)) return l.vTwoDecimals;
  final v = double.parse(s);
  if (v < 0.01) return l.vAtLeastCent;
  if (v > 9999999999.99) return l.vAmountTooLarge;
  return null;
}

/// Meal quantity: 0.01 – 99.99, at most 2 decimals.
String? validateQuantity(String? input) {
  final l = currentL10n();
  final s = asciiDigits((input ?? '').trim());
  if (s.isEmpty) return l.vEnterQuantity;
  if (!_decimal2.hasMatch(s)) return l.vTwoDecimals;
  final v = double.parse(s);
  if (v < 0.01) return l.vAtLeastCent;
  if (v > 99.99) return l.vQuantityMax;
  return null;
}

String? validateRequired(String? input, String message) => (input ?? '').trim().isEmpty ? message : null;

String? validateMaxLength(String? input, int max) =>
    (input ?? '').trim().length > max ? currentL10n().vMaxChars(max) : null;
