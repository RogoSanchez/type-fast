import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

///
/// - Tipografía**: JetBrains Mono en todo el `textTheme` (vibe terminal).
/// - Trazo negro puro** de 4px en botones, inputs y tarjetas.
/// - Esquinas rectas** (0px): la estética brutalista exige 90° limpios.
/// - Sombras duras offset** (sin blur): los objetos parecen "sticker".
/// - Colores planos** sin gradientes ni glassmorphism.
ThemeData buildTheme() {
  final mono = GoogleFonts.jetBrainsMono().fontFamily;

  final scheme = const ColorScheme.dark(
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryContainer: AppColors.primaryContainer,
    onPrimaryContainer: AppColors.onPrimaryContainer,
    secondary: AppColors.secondary,
    onSecondary: AppColors.onSecondary,
    secondaryContainer: AppColors.secondaryContainer,
    onSecondaryContainer: AppColors.onSecondaryContainer,
    tertiary: AppColors.tertiary,
    onTertiary: AppColors.onTertiary,
    tertiaryContainer: AppColors.tertiaryContainer,
    onTertiaryContainer: AppColors.onTertiaryContainer,
    error: AppColors.error,
    onError: AppColors.onError,
    errorContainer: AppColors.errorContainer,
    onErrorContainer: AppColors.onErrorContainer,
    surface: AppColors.surface,
    onSurface: AppColors.onSurface,
    surfaceContainerHighest: AppColors.surfaceVariant,
    onSurfaceVariant: AppColors.onSurfaceVariant,
    outline: AppColors.outline,
    outlineVariant: AppColors.outlineVariant,
  );

  // Trazo negro puro de 4px (border-4 border-black del HTML).
  const hardBorder = BorderSide(color: AppColors.stroke, width: 4);
  const thinBorder = BorderSide(color: AppColors.stroke, width: 2);

  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: mono,
  );

  TextStyle monoStyle({
    double? fontSize,
    FontWeight? fontWeight,
    double? letterSpacing,
    Color? color,
  }) => GoogleFonts.jetBrainsMono(
    fontSize: fontSize,
    fontWeight: fontWeight,
    letterSpacing: letterSpacing,
    color: color,
  );

  return base.copyWith(
    // ── Tipografía (DESIGN.md: display-hero / headline / label-mono) ─────
    textTheme: base.textTheme.copyWith(
      displayLarge: monoStyle(
        fontSize: 40,
        fontWeight: FontWeight.w800,
        letterSpacing: -2,
        color: AppColors.primaryContainer,
      ),
      displayMedium: monoStyle(
        fontSize: 40,
        fontWeight: FontWeight.w800,
        letterSpacing: -1,
        color: AppColors.onSurface,
      ),
      displaySmall: monoStyle(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        color: AppColors.onSurface,
      ),
      headlineLarge: monoStyle(
        fontSize: 48,
        fontWeight: FontWeight.w800,
        letterSpacing: -1,
        color: AppColors.onSurface,
      ),
      headlineMedium: monoStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: AppColors.onSurface,
      ),
      titleLarge: monoStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.onSurface,
      ),
      titleMedium: monoStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.onSurface,
      ),
      bodyLarge: monoStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: AppColors.onSurface,
      ),
      bodyMedium: monoStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppColors.onSurface,
      ),
      bodySmall: monoStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.onSurfaceVariant,
      ),
      labelLarge: monoStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        letterSpacing: 1,
        color: AppColors.onSurface,
      ),
      labelMedium: monoStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.onSurface,
      ),
      labelSmall: monoStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
        color: AppColors.onSurfaceVariant,
      ),
    ),

    // ── Barra de app: plana, borde negro inferior ────────────────────────
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      foregroundColor: AppColors.onSurface,
      titleTextStyle: monoStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: AppColors.onSurface,
      ),
      shape: const Border(
        bottom: BorderSide(color: AppColors.stroke, width: 4),
      ),
    ),

    // ── Botones: rectos, borde negro 4px, sombra dura ────────────────────
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primaryContainer,
        foregroundColor: AppColors.onPrimaryContainer,
        minimumSize: const Size.fromHeight(56),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        shape: const RoundedRectangleBorder(side: hardBorder),
        elevation: 0,
        textStyle: monoStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        minimumSize: const Size.fromHeight(56),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        shape: const RoundedRectangleBorder(side: hardBorder),
        elevation: 0,
        shadowColor: AppColors.shadow,
        textStyle: monoStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        minimumSize: const Size.fromHeight(56),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        shape: const RoundedRectangleBorder(side: hardBorder),
        side: hardBorder,
        textStyle: monoStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primaryContainer,
        textStyle: monoStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),

    // ── Inputs: relleno surface-bright, borde negro 4px ──────────────────
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceBright,
      hintStyle: monoStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: AppColors.onSurfaceVariant,
      ),

      labelStyle: monoStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.onSurface,
      ),

      prefixIconColor: AppColors.onSurfaceVariant,
      suffixIconColor: AppColors.onSurfaceVariant,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: const OutlineInputBorder(borderSide: hardBorder),
      enabledBorder: const OutlineInputBorder(borderSide: hardBorder),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.primaryContainer, width: 4),
      ),
      errorBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.error, width: 4),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.error, width: 4),
      ),
    ),

    // ── Cards: fondo surface-container, borde negro 4px ──────────────────
    cardTheme: CardThemeData(
      color: AppColors.surfaceContainer,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(side: hardBorder),
      shadowColor: AppColors.shadow,
    ),

    // ── Dialog: esquinas rectas, borde negro, sombra offset ──────────────
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surfaceContainer,
      elevation: 0,
      shape: const RoundedRectangleBorder(side: hardBorder),
      titleTextStyle: monoStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: AppColors.onSurface,
      ),
      contentTextStyle: monoStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.onSurfaceVariant,
      ),
    ),

    // ── SnackBar ──────────────────────────────────────────────────────────
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.surfaceContainerHigh,
      contentTextStyle: monoStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurface,
      ),
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(side: thinBorder),
    ),

    // ── Switch / check (flat) ─────────────────────────────────────────────
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.onPrimaryContainer
            : AppColors.onSurfaceVariant,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.primaryContainer
            : AppColors.surfaceVariant,
      ),
      trackOutlineColor: WidgetStateProperty.all(AppColors.stroke),
    ),

    // ── Progress: duro, no degradado ──────────────────────────────────────
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primaryContainer,
      linearTrackColor: AppColors.surfaceVariant,
      circularTrackColor: AppColors.surfaceVariant,
    ),

    // ── Divisores y fondos de listas ──────────────────────────────────────
    dividerTheme: const DividerThemeData(
      color: AppColors.outlineVariant,
      thickness: 2,
    ),
    listTileTheme: ListTileThemeData(
      textColor: AppColors.onSurface,
      iconColor: AppColors.onSurfaceVariant,
      shape: const RoundedRectangleBorder(),
    ),
  );
}
