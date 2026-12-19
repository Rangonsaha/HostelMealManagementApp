import 'package:material_ui/material_ui.dart';

/// Colour roles for the app. Screens read these through `context.palette`,
/// never through raw hex values, so light and dark stay in step.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.primary,
    required this.onPrimary,
    required this.primarySoft,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.divider,
    required this.success,
    required this.error,
    required this.errorSoft,
    required this.pending,
    required this.pendingSoft,
  });

  final Color primary;
  final Color onPrimary;

  /// Selected and pressed fills (navigation indicator, selected chips).
  final Color primarySoft;
  final Color background;
  final Color surface;

  /// Placeholder fills: skeletons and quiet input backgrounds.
  final Color surfaceMuted;
  final Color textPrimary;
  final Color textSecondary;

  /// Hints and "nothing here" dashes. Not for text people need to read.
  final Color textTertiary;
  final Color divider;
  final Color success;
  final Color error;
  final Color errorSoft;

  /// A meal request waiting for an admin.
  final Color pending;
  final Color pendingSoft;

  /// White text and light illustrations on the home summary in both themes.
  static const summaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B5147), Color(0xFF13745F)],
  );
  static const onSummary = Color(0xFFFFFFFF);
  static const summaryTint = Color(0xFFBCECDD);
  static const summarySun = Color(0xFFFFD586);

  static const light = AppPalette(
    primary: Color(0xFF146C5A),
    onPrimary: Color(0xFFFFFFFF),
    primarySoft: Color(0xFFE3EFEC),
    background: Color(0xFFF7F8FA),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFEEF0F0),
    textPrimary: Color(0xFF172B27),
    textSecondary: Color(0xFF737B80),
    textTertiary: Color(0xFFA9B0B3),
    divider: Color(0xFFE7EAE9),
    success: Color(0xFF15803D),
    error: Color(0xFFC24141),
    errorSoft: Color(0xFFFBEDED),
    pending: Color(0xFF9A5B00),
    pendingSoft: Color(0xFFFCF3E3),
  );

  static const dark = AppPalette(
    primary: Color(0xFF5FBFA6),
    onPrimary: Color(0xFF00382D),
    primarySoft: Color(0xFF1C3631),
    background: Color(0xFF0F1513),
    surface: Color(0xFF171E1C),
    surfaceMuted: Color(0xFF222B28),
    textPrimary: Color(0xFFE5ECEA),
    textSecondary: Color(0xFF9AA5A2),
    textTertiary: Color(0xFF66706D),
    divider: Color(0xFF29322F),
    success: Color(0xFF4CC27A),
    error: Color(0xFFEE7B7B),
    errorSoft: Color(0xFF3A1F1F),
    pending: Color(0xFFE5A64A),
    pendingSoft: Color(0xFF392C17),
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) => (other == null || t < 0.5) ? this : other;
}

/// 4-point spacing scale.
abstract final class Space {
  static const double x1 = 4;
  static const double x2 = 8;
  static const double x3 = 12;
  static const double x4 = 16;
  static const double x5 = 20;
  static const double x6 = 24;
  static const double x8 = 32;

  /// Horizontal screen padding.
  static const double page = 16;

  /// Bottom padding for scroll views that sit under a floating button.
  static const double fabClearance = 96;
}

abstract final class Radii {
  /// Inputs, buttons, small surfaces.
  static const double sm = 10;

  /// Grouped lists, sheets' inner blocks.
  static const double md = 12;

  /// The one primary surface on a screen (e.g. the balance statement), dialogs.
  static const double lg = 14;
}

abstract final class Motion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 220);
  static const Curve curve = Curves.easeOutCubic;

  /// Zero when the user asked the OS to reduce motion.
  static Duration of(BuildContext context, Duration d) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false ? Duration.zero : d;
}

/// Minimum touch target.
const double kTouchTarget = 48;

extension PaletteContext on BuildContext {
  /// The app palette. Falls back to the light palette when a widget is shown
  /// outside the app theme (e.g. in a bare test harness).
  AppPalette get palette => Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
