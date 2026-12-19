import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';

export '../l10n/app_localizations.dart';

/// The languages the app is translated into, in the order the language picker lists them.
const supportedAppLocales = [Locale('en'), Locale('bn')];

extension L10nContext on BuildContext {
  /// The app's strings for the current language. Falls back to English where the app's
  /// localizations aren't installed (for example a bare MaterialApp in a widget test).
  AppLocalizations get l10n => Localizations.of<AppLocalizations>(this, AppLocalizations) ?? currentL10n();
}

/// The strings for the language currently in use, for code that has no [BuildContext]
/// (validators, error messages, enum labels). The app keeps [Intl.defaultLocale] in step
/// with the language shown, and rebuilds everything when it changes.
AppLocalizations currentL10n() {
  final code = Intl.defaultLocale?.split(RegExp('[-_]')).first;
  return lookupAppLocalizations(Locale(code == 'bn' ? 'bn' : 'en'));
}

/// True while the app is shown in Bangla.
bool get isBangla => Intl.defaultLocale?.startsWith('bn') ?? false;

/// Localize the standard API names, preserving custom hostel meal types.
String mealName(BuildContext context, String name) => localizedMealName(context.l10n, name);

String localizedMealName(AppLocalizations l, String name) => switch (name.trim().toLowerCase()) {
  'breakfast' => l.mealBreakfast,
  'lunch' => l.mealLunch,
  'dinner' => l.mealDinner,
  _ => name,
};

/// Turns Bangla digits (০–৯) into ASCII digits, so values typed on a Bangla keyboard parse.
String asciiDigits(String input) {
  final b = StringBuffer();
  for (final r in input.runes) {
    b.writeCharCode(r >= 0x09E6 && r <= 0x09EF ? r - 0x09E6 + 0x30 : r);
  }
  return b.toString();
}
