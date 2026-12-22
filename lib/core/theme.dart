import 'package:material_ui/material_ui.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/design/typography.dart';

/// The app theme, built from [AppPalette] and [AppType]. Component defaults live
/// here so screens don't restyle buttons, inputs or lists one by one.
ThemeData buildTheme(Brightness brightness) {
  final p = brightness == Brightness.light ? AppPalette.light : AppPalette.dark;

  final scheme = ColorScheme(
    brightness: brightness,
    primary: p.primary,
    onPrimary: p.onPrimary,
    primaryContainer: p.primarySoft,
    onPrimaryContainer: p.primary,
    secondary: p.primary,
    onSecondary: p.onPrimary,
    secondaryContainer: p.primarySoft,
    onSecondaryContainer: p.textPrimary,
    tertiary: p.pending,
    onTertiary: p.onPrimary,
    error: p.error,
    onError: p.onPrimary,
    errorContainer: p.errorSoft,
    onErrorContainer: p.error,
    surface: p.surface,
    onSurface: p.textPrimary,
    onSurfaceVariant: p.textSecondary,
    surfaceContainerLowest: p.surface,
    surfaceContainerLow: p.background,
    surfaceContainer: p.surface,
    surfaceContainerHigh: p.surface,
    surfaceContainerHighest: p.surfaceMuted,
    outline: p.textTertiary,
    outlineVariant: p.divider,
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: p.textPrimary,
    onInverseSurface: p.surface,
    inversePrimary: p.primarySoft,
    surfaceTint: Colors.transparent,
  );

  final text = AppType.textTheme(p.textPrimary, p.textSecondary);
  final smallRadius = BorderRadius.circular(Radii.sm);
  final buttonShape = RoundedRectangleBorder(borderRadius: smallRadius);
  const buttonSize = Size(64, kTouchTarget);

  OutlineInputBorder inputBorder(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: smallRadius,
    borderSide: BorderSide(color: c, width: w),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: AppType.family,
    fontFamilyFallback: AppType.fallback,
    textTheme: text,
    scaffoldBackgroundColor: p.background,
    canvasColor: p.background,
    dividerColor: p.divider,
    splashFactory: InkSparkle.splashFactory,
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    extensions: [p],

    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: p.background,
      foregroundColor: p.textPrimary,
      surfaceTintColor: Colors.transparent,
      titleSpacing: Space.page,
      titleTextStyle: AppType.title.copyWith(color: p.textPrimary),
      iconTheme: IconThemeData(color: p.textPrimary, size: 22),
    ),

    navigationBarTheme: NavigationBarThemeData(
      height: 64,
      elevation: 0,
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: p.primarySoft,
      indicatorShape: RoundedRectangleBorder(borderRadius: smallRadius),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => AppType.caption.copyWith(
          color: s.contains(WidgetState.selected) ? p.textPrimary : p.textSecondary,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(size: 22, color: s.contains(WidgetState.selected) ? p.primary : p.textSecondary),
      ),
    ),

    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        side: BorderSide(color: p.divider),
      ),
    ),

    dividerTheme: DividerThemeData(color: p.divider, thickness: 1, space: 1),

    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: Space.page),
      minVerticalPadding: Space.x3,
      iconColor: p.textSecondary,
      textColor: p.textPrimary,
      titleTextStyle: AppType.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.w500),
      subtitleTextStyle: AppType.secondary.copyWith(color: p.textSecondary),
      leadingAndTrailingTextStyle: AppType.bodyStrong.tabular.copyWith(color: p.textPrimary),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: Space.x4, vertical: Space.x4),
      border: inputBorder(p.divider),
      enabledBorder: inputBorder(p.divider),
      focusedBorder: inputBorder(p.primary, 1.5),
      errorBorder: inputBorder(p.error),
      focusedErrorBorder: inputBorder(p.error, 1.5),
      disabledBorder: inputBorder(p.divider),
      labelStyle: AppType.body.copyWith(color: p.textSecondary),
      floatingLabelStyle: AppType.label.copyWith(color: p.primary),
      hintStyle: AppType.body.copyWith(color: p.textTertiary),
      helperStyle: AppType.secondary.copyWith(color: p.textSecondary),
      errorStyle: AppType.secondary.copyWith(color: p.error),
      prefixIconColor: p.textSecondary,
      suffixIconColor: p.textSecondary,
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: text.labelLarge,
        disabledBackgroundColor: p.surfaceMuted,
        disabledForegroundColor: p.textTertiary,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        shape: buttonShape,
        foregroundColor: p.textPrimary,
        side: BorderSide(color: p.divider),
        textStyle: text.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 40),
        shape: buttonShape,
        foregroundColor: p.primary,
        textStyle: text.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: Space.x3),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: p.textPrimary, disabledForegroundColor: p.textTertiary),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 1,
      focusElevation: 1,
      hoverElevation: 2,
      highlightElevation: 2,
      backgroundColor: p.primary,
      foregroundColor: p.onPrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.lg)),
      extendedTextStyle: text.labelLarge,
    ),

    chipTheme: ChipThemeData(
      backgroundColor: p.surface,
      selectedColor: p.primarySoft,
      side: BorderSide(color: p.divider),
      shape: RoundedRectangleBorder(borderRadius: smallRadius),
      labelStyle: AppType.label.copyWith(color: p.textPrimary),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: Space.x2, vertical: Space.x2),
    ),

    tabBarTheme: TabBarThemeData(
      labelColor: p.textPrimary,
      unselectedLabelColor: p.textSecondary,
      labelStyle: AppType.bodyStrong,
      unselectedLabelStyle: AppType.body.copyWith(fontWeight: FontWeight.w500),
      indicatorColor: p.primary,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: p.divider,
    ),

    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: p.textPrimary,
      contentTextStyle: AppType.body.copyWith(color: p.surface),
      actionTextColor: p.primarySoft,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: smallRadius),
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.lg)),
      titleTextStyle: AppType.heading.copyWith(color: p.textPrimary, fontSize: 18),
      contentTextStyle: AppType.body.copyWith(color: p.textSecondary),
    ),

    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      showDragHandle: true,
      dragHandleColor: p.divider,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.lg))),
    ),

    popupMenuTheme: PopupMenuThemeData(
      color: p.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: smallRadius,
        side: BorderSide(color: p.divider),
      ),
      textStyle: AppType.body.copyWith(color: p.textPrimary),
    ),

    switchTheme: SwitchThemeData(
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.transparent : p.divider,
      ),
    ),

    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: p.primary,
      linearTrackColor: p.surfaceMuted,
      circularTrackColor: Colors.transparent,
    ),

    datePickerTheme: DatePickerThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.lg)),
    ),
  );
}
