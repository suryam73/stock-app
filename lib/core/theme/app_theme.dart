import 'package:flutter/material.dart';

import 'colors.dart';

const _family = 'Inter';
const _fallback = ['NotoSansTamil'];

TextStyle _t(double size, double weight, {double? height, double? spacing}) =>
    TextStyle(
      fontFamily: _family,
      fontFamilyFallback: _fallback,
      fontSize: size,
      height: height ?? 1.35,
      letterSpacing: spacing,
      fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
      fontVariations: [FontVariation.weight(weight)],
    );

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.light ? CsColors.light : CsColors.dark;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.primary,
    onPrimary: c.onPrimary,
    primaryContainer: c.primarySoft,
    onPrimaryContainer: c.ink,
    secondary: c.accent,
    onSecondary: c.onAccent,
    secondaryContainer: c.accentSoft,
    onSecondaryContainer: c.ink,
    tertiary: c.green,
    onTertiary: brightness == Brightness.light ? Colors.white : c.bg,
    error: c.red,
    onError: brightness == Brightness.light ? Colors.white : c.bg,
    errorContainer: c.redSoft,
    onErrorContainer: c.red,
    surface: c.card,
    onSurface: c.ink,
    onSurfaceVariant: c.mute,
    surfaceContainerLowest: c.bg,
    surfaceContainerLow: c.bg,
    surfaceContainer: c.card,
    surfaceContainerHigh: c.card,
    surfaceContainerHighest: c.line,
    outline: c.line,
    outlineVariant: c.line,
  );

  final text = TextTheme(
    displayMedium: _t(32, 700, height: 1.1, spacing: -0.5),
    displaySmall: _t(28, 700, spacing: -0.4),
    headlineMedium: _t(24, 700, spacing: -0.3),
    headlineSmall: _t(21, 700),
    titleLarge: _t(19, 700),
    titleMedium: _t(17, 600),
    titleSmall: _t(15, 600),
    bodyLarge: _t(17, 400, height: 1.35),
    bodyMedium: _t(15, 400, height: 1.35),
    bodySmall: _t(14, 400, height: 1.35),
    labelLarge: _t(16, 600),
    labelMedium: _t(14, 600),
    labelSmall: _t(13, 600),
  ).apply(bodyColor: c.ink, displayColor: c.ink);

  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(Radii.input),
    borderSide: BorderSide(color: c.line, width: 1),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.bg,
    canvasColor: c.bg,
    fontFamily: _family,
    fontFamilyFallback: _fallback,
    textTheme: text,
    extensions: [c],
    appBarTheme: AppBarTheme(
      backgroundColor: c.bg,
      foregroundColor: c.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.headlineSmall,
    ),
    cardTheme: CardThemeData(
      color: c.card,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.card),
        side: BorderSide(color: c.line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.card,
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(color: c.ink, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      labelStyle: text.labelMedium?.copyWith(color: c.mute),
      hintStyle: text.bodyLarge?.copyWith(color: c.mute),
      prefixIconColor: c.mute,
      suffixIconColor: c.mute,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.accent,
        foregroundColor: c.onAccent,
        disabledBackgroundColor: c.accent.withValues(alpha: 0.4),
        disabledForegroundColor: c.onAccent.withValues(alpha: 0.6),
        minimumSize: const Size(48, 52),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        textStyle: _t(17, 600),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.card),
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: c.ink,
        minimumSize: const Size(48, 48),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.ink,
        backgroundColor: c.card,
        minimumSize: const Size(48, 48),
        side: BorderSide(color: c.line),
        textStyle: text.labelLarge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.chip),
        ),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.accent,
      foregroundColor: c.onAccent,
      extendedTextStyle: _t(16, 600),
      shape: const StadiumBorder(),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: c.card,
      showDragHandle: true,
      dragHandleColor: c.line,
      dragHandleSize: const Size(42, 4),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      titleTextStyle: text.headlineSmall,
      contentTextStyle: text.bodyLarge,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.card,
      selectedColor: c.primary,
      checkmarkColor: c.onPrimary,
      showCheckmark: false,
      side: WidgetStateBorderSide.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? BorderSide.none
            : BorderSide(color: c.line),
      ),
      labelStyle: text.labelMedium?.copyWith(color: c.ink),
      secondaryLabelStyle: text.labelMedium?.copyWith(color: c.onPrimary),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.chip),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.ink,
        textStyle: text.labelLarge,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: c.primary,
        selectedForegroundColor: c.onPrimary,
        backgroundColor: c.card,
        foregroundColor: c.ink,
        side: BorderSide(color: c.line),
        textStyle: text.labelMedium,
      ),
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? c.primary
            : c.line.withValues(alpha: 0.8),
      ),
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.card : c.card,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary),
    dividerTheme: DividerThemeData(color: c.line, space: 1),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.ink,
      contentTextStyle: text.labelLarge?.copyWith(color: c.bg),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: c.ink,
        borderRadius: BorderRadius.circular(10),
      ),
      textStyle: text.labelSmall?.copyWith(color: c.bg),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.card,
      indicatorColor: Colors.transparent,
      labelTextStyle: WidgetStatePropertyAll(text.labelSmall),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}
