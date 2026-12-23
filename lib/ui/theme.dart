import 'package:material_ui/material_ui.dart';

/// Shared design tokens for the GrainStock dark trading look.
const background = Color(0xFF1C1A18);
const surface = Color(0xFF27241F);
const surfaceRaised = Color(0xFF33302A);
const amber = Color(0xFFF5A00C);
const ink = Color(0xFFF5F3EF);
const muted = Color(0xFF9A948C);
const gain = Color(0xFF4CB944);
const loss = Color(0xFFE5484D);
const hairline = Color(0xFF3A3630);

// Descriptive aliases kept for older references.
const inkColor = ink;
const mutedColor = muted;
const pageBackground = background;

const pagePadding = EdgeInsets.fromLTRB(16, 12, 16, 28);

ThemeData grainStockTheme() => ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  scaffoldBackgroundColor: background,
  canvasColor: background,
  colorScheme: const ColorScheme.dark(
    primary: amber,
    onPrimary: background,
    secondary: amber,
    onSecondary: background,
    surface: surface,
    onSurface: ink,
    onSurfaceVariant: muted,
    error: loss,
    onError: ink,
    outline: hairline,
    outlineVariant: hairline,
    primaryContainer: surfaceRaised,
    onPrimaryContainer: ink,
    tertiaryContainer: surfaceRaised,
    onTertiaryContainer: ink,
    errorContainer: Color(0xFF3A2224),
    onErrorContainer: Color(0xFFFFC9CB),
    surfaceContainerHighest: surfaceRaised,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: background,
    foregroundColor: ink,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: false,
    titleTextStyle: TextStyle(
      color: ink,
      fontSize: 20,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
    ),
  ),
  cardTheme: CardThemeData(
    color: surface,
    elevation: 0,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: hairline),
    ),
  ),
  dividerTheme: const DividerThemeData(color: hairline, thickness: 1, space: 1),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: surface,
    hintStyle: const TextStyle(color: muted),
    labelStyle: const TextStyle(color: muted),
    prefixStyle: const TextStyle(color: muted),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: hairline),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: amber, width: 1.5),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: amber,
      foregroundColor: background,
      disabledBackgroundColor: surfaceRaised,
      disabledForegroundColor: muted,
      minimumSize: const Size(48, 48),
      textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: ink,
      disabledForegroundColor: muted,
      minimumSize: const Size(48, 48),
      side: const BorderSide(color: hairline),
      textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: ink,
      minimumSize: const Size(48, 48),
      shape: const StadiumBorder(),
    ),
  ),
  chipTheme: ChipThemeData(
    backgroundColor: surface,
    selectedColor: amber,
    disabledColor: surface,
    labelStyle: const TextStyle(color: ink, fontWeight: FontWeight.w600),
    secondaryLabelStyle: const TextStyle(
      color: background,
      fontWeight: FontWeight.w700,
    ),
    side: const BorderSide(color: hairline),
    shape: const StadiumBorder(),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  ),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: surface,
    indicatorColor: amber,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    height: 64,
    iconTheme: WidgetStateProperty.resolveWith(
      (states) => IconThemeData(
        color: states.contains(WidgetState.selected) ? background : muted,
      ),
    ),
    labelTextStyle: WidgetStateProperty.resolveWith(
      (states) => TextStyle(
        color: states.contains(WidgetState.selected) ? ink : muted,
        fontSize: 11,
        fontWeight: states.contains(WidgetState.selected)
            ? FontWeight.w700
            : FontWeight.w500,
      ),
    ),
  ),
  navigationRailTheme: const NavigationRailThemeData(
    backgroundColor: surface,
    indicatorColor: amber,
    selectedIconTheme: IconThemeData(color: background),
    unselectedIconTheme: IconThemeData(color: muted),
    selectedLabelTextStyle: TextStyle(
      color: ink,
      fontWeight: FontWeight.w700,
      fontSize: 11,
    ),
    unselectedLabelTextStyle: TextStyle(color: muted, fontSize: 11),
  ),
  switchTheme: SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected) ? background : muted,
    ),
    trackColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected) ? amber : surfaceRaised,
    ),
    trackOutlineColor: const WidgetStatePropertyAll(hairline),
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: surface,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
  ),
  snackBarTheme: const SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    backgroundColor: surfaceRaised,
    contentTextStyle: TextStyle(color: ink),
  ),
  progressIndicatorTheme: const ProgressIndicatorThemeData(
    color: amber,
    linearTrackColor: surfaceRaised,
  ),
  textTheme: const TextTheme(
    displayLarge: TextStyle(color: ink, fontWeight: FontWeight.w700),
    displayMedium: TextStyle(color: ink, fontWeight: FontWeight.w700),
    displaySmall: TextStyle(color: ink, fontWeight: FontWeight.w700),
    headlineLarge: TextStyle(color: ink, fontWeight: FontWeight.w700),
    headlineMedium: TextStyle(color: ink, fontWeight: FontWeight.w700),
    headlineSmall: TextStyle(color: ink, fontWeight: FontWeight.w700),
    titleLarge: TextStyle(color: ink, fontWeight: FontWeight.w700),
    titleMedium: TextStyle(color: ink, fontWeight: FontWeight.w600),
    titleSmall: TextStyle(color: ink, fontWeight: FontWeight.w600),
    bodyLarge: TextStyle(color: ink),
    bodyMedium: TextStyle(color: ink),
    bodySmall: TextStyle(color: muted),
    labelLarge: TextStyle(color: ink, fontWeight: FontWeight.w600),
    labelMedium: TextStyle(color: muted, fontWeight: FontWeight.w500),
    labelSmall: TextStyle(color: muted, fontWeight: FontWeight.w500),
  ),
);
