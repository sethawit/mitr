import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// "Warm companionship": warm ivory ground, deep-ink text, one deep-teal
/// brand accent, soft sage for guidance surfaces and gentle peach for
/// highlights. Danger and peach colors are reserved for status.
class AppColors {
  static const background = Color(0xFFFAF7F2); // warm ivory
  static const surface = Color(0xFFFFFFFF);
  static const surfaceSunken = Color(0xFFF2EEE6);
  static const border = Color(0xFFE7E3DA);
  static const ink = Color(0xFF243B35); // deep ink
  static const inkMuted = Color(0xFF5E706A);
  static const inkFaint = Color(0xFF97A49F);

  static const accent = Color(0xFF2F665B); // deep teal
  static const accentSoft = Color(0xFFDCE8DF); // soft sage

  /// Gentle peach: highlights and illustration only, never body text.
  static const peach = Color(0xFFF2C6AE);
  static const peachSoft = Color(0xFFFBEADF);

  /// Dark plan card on Home.
  static const hero = ink;
  static const heroInk = background;
  static const heroMuted = Color(0xFFB7C7BF);

  static const danger = Color(0xFFA63D32);
  static const dangerSoft = Color(0xFFF6E4E1);

  /// A darkened peach so it reads on ivory.
  static const peachDeep = Color(0xFF9A5434);
}

const fontFamily = 'Anuphan';
const monoFamily = 'PlexMono';

/// Anuphan ships as a variable font, so weight must also drive the `wght`
/// axis or every weight renders as Regular.
TextStyle typeStyle(
  double size,
  int weight, {
  double height = 1.35,
  double letterSpacing = 0,
  Color color = AppColors.ink,
}) => TextStyle(
  fontFamily: fontFamily,
  fontSize: size,
  fontWeight: FontWeight.values[(weight ~/ 100) - 1],
  fontVariations: [FontVariation('wght', weight.toDouble())],
  height: height,
  letterSpacing: letterSpacing,
  color: color,
);

/// Tabular numbers / IDs / amounts.
TextStyle monoStyle({
  double size = 13,
  Color color = AppColors.ink,
  int weight = 400,
}) => TextStyle(
  fontFamily: monoFamily,
  // Plex Mono has no Thai glyphs.
  fontFamilyFallback: const [fontFamily],
  fontSize: size,
  fontWeight: weight >= 500 ? FontWeight.w500 : FontWeight.w400,
  color: color,
  letterSpacing: -0.2,
);

/// Expo-out curve used for all UI motion.
const motionCurve = Cubic(0.16, 1, 0.3, 1);

bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

ThemeData buildTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.accent,
        brightness: Brightness.light,
      ).copyWith(
        primary: AppColors.accent,
        onPrimary: Colors.white,
        primaryContainer: AppColors.accentSoft,
        onPrimaryContainer: AppColors.accent,
        secondary: AppColors.inkMuted,
        secondaryContainer: AppColors.accentSoft,
        onSecondaryContainer: AppColors.ink,
        tertiary: AppColors.peachDeep,
        tertiaryContainer: AppColors.peachSoft,
        surface: AppColors.surface,
        onSurface: AppColors.ink,
        onSurfaceVariant: AppColors.inkMuted,
        surfaceContainerLowest: AppColors.surface,
        surfaceContainerLow: AppColors.surface,
        surfaceContainer: AppColors.background,
        surfaceContainerHigh: AppColors.surfaceSunken,
        surfaceContainerHighest: AppColors.surfaceSunken,
        outline: AppColors.inkFaint,
        outlineVariant: AppColors.border,
        error: AppColors.danger,
      );

  final text = TextTheme(
    displaySmall: typeStyle(34, 600, height: 1.12, letterSpacing: -0.9),
    headlineMedium: typeStyle(28, 600, height: 1.18, letterSpacing: -0.6),
    headlineSmall: typeStyle(24, 600, height: 1.2, letterSpacing: -0.4),
    titleLarge: typeStyle(20, 600, height: 1.25, letterSpacing: -0.25),
    titleMedium: typeStyle(17, 600, height: 1.3, letterSpacing: -0.1),
    titleSmall: typeStyle(15, 600, height: 1.3),
    bodyLarge: typeStyle(17, 400, height: 1.55),
    bodyMedium: typeStyle(15, 400, height: 1.5),
    bodySmall: typeStyle(13, 400, height: 1.45, color: AppColors.inkMuted),
    labelLarge: typeStyle(15, 600, height: 1.2),
    labelMedium: typeStyle(13, 500, height: 1.2),
    labelSmall: typeStyle(
      11,
      600,
      height: 1.2,
      letterSpacing: 1.1,
      color: AppColors.inkMuted,
    ),
  );

  final radius = BorderRadius.circular(14);
  const side = BorderSide(color: AppColors.border);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: fontFamily,
    textTheme: text,
    scaffoldBackgroundColor: AppColors.background,
    // Next slides in from the right, back slides out, and an edge swipe
    // goes back, on every platform.
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    splashFactory: InkSparkle.splashFactory,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 16,
      titleTextStyle: text.titleLarge,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: side,
      ),
      margin: EdgeInsets.zero,
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      space: 1,
      thickness: 1,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      labelStyle: text.labelMedium?.copyWith(color: AppColors.inkMuted),
      floatingLabelStyle: text.labelMedium?.copyWith(color: AppColors.ink),
      hintStyle: text.bodyMedium?.copyWith(color: AppColors.inkFaint),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(borderRadius: radius, borderSide: side),
      enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: side),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppColors.danger),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 50),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: radius),
        textStyle: text.labelLarge,
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 50),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        shape: RoundedRectangleBorder(borderRadius: radius),
        side: side,
        foregroundColor: AppColors.ink,
        textStyle: text.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 44),
        foregroundColor: AppColors.accent,
        textStyle: text.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.accentSoft,
      side: side,
      labelStyle: text.labelMedium,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: AppColors.surface,
        selectedBackgroundColor: AppColors.accentSoft,
        selectedForegroundColor: AppColors.accent,
        side: side,
        textStyle: text.labelMedium,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.accentSoft,
      height: 68,
      labelTextStyle: WidgetStatePropertyAll(text.labelMedium),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected)
              ? AppColors.accent
              : AppColors.inkMuted,
        ),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.accentSoft,
      selectedIconTheme: const IconThemeData(color: AppColors.accent),
      unselectedIconTheme: const IconThemeData(color: AppColors.inkMuted),
      selectedLabelTextStyle: text.labelMedium?.copyWith(
        color: AppColors.accent,
      ),
      unselectedLabelTextStyle: text.labelMedium?.copyWith(
        color: AppColors.inkMuted,
      ),
    ),
    listTileTheme: ListTileThemeData(
      minVerticalPadding: 12,
      iconColor: AppColors.inkMuted,
      titleTextStyle: text.titleSmall,
      subtitleTextStyle: text.bodySmall,
    ),
    switchTheme: SwitchThemeData(
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.accent
            : AppColors.border,
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyMedium,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      contentTextStyle: text.bodyMedium?.copyWith(color: AppColors.heroInk),
      shape: RoundedRectangleBorder(borderRadius: radius),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.accent,
      linearTrackColor: AppColors.surfaceSunken,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.ink,
      foregroundColor: AppColors.heroInk,
      elevation: 0,
      highlightElevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      extendedTextStyle: text.labelLarge,
    ),
    expansionTileTheme: const ExpansionTileThemeData(
      shape: Border(),
      collapsedShape: Border(),
    ),
  );
}
