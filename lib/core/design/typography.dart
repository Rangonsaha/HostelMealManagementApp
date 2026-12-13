import 'package:material_ui/material_ui.dart';

/// Type scale. One family (Plus Jakarta Sans) with Noto Sans Bengali behind it
/// for Bangla text and the Taka sign.
///
/// Styles carry no colour: the theme or the widget decides that.
abstract final class AppType {
  static const String family = 'PlusJakartaSans';
  static const List<String> fallback = ['NotoSansBengali'];

  static const _base = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The balance figure on Home. Use with [tabular].
  static final display = _base.copyWith(
    fontSize: 34,
    height: 40 / 34,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.8,
  );

  /// Screen titles.
  static final title = _base.copyWith(fontSize: 20, height: 26 / 20, fontWeight: FontWeight.w700, letterSpacing: -0.3);

  /// Section headings.
  static final heading = _base.copyWith(
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
  );

  static final body = _base.copyWith(fontSize: 15, height: 22 / 15, fontWeight: FontWeight.w400);
  static final bodyStrong = _base.copyWith(fontSize: 15, height: 22 / 15, fontWeight: FontWeight.w600);

  /// Supporting text under a row title.
  static final secondary = _base.copyWith(fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w400);
  static final label = _base.copyWith(fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w500);
  static final caption = _base.copyWith(fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w500);

  static TextTheme textTheme(Color primaryText, Color secondaryText) => TextTheme(
    displaySmall: display.copyWith(color: primaryText),
    headlineSmall: _base.copyWith(fontSize: 22, height: 28 / 22, fontWeight: FontWeight.w700, color: primaryText),
    titleLarge: title.copyWith(color: primaryText),
    titleMedium: heading.copyWith(color: primaryText),
    titleSmall: bodyStrong.copyWith(color: primaryText),
    bodyLarge: _base.copyWith(fontSize: 16, height: 24 / 16, color: primaryText),
    bodyMedium: body.copyWith(color: primaryText),
    bodySmall: secondary.copyWith(color: secondaryText),
    labelLarge: _base.copyWith(fontSize: 15, height: 20 / 15, fontWeight: FontWeight.w600, color: primaryText),
    labelMedium: label.copyWith(color: primaryText),
    labelSmall: caption.copyWith(color: secondaryText),
  );
}

extension TabularFigures on TextStyle {
  /// Equal-width digits, so amounts line up in columns and don't jitter when they change.
  TextStyle get tabular => copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
