import 'package:flutter/material.dart';



abstract final class AppColors {
  static const Color background = Color(0xFF10131A);
  static const Color surface = Color(0xFF10131A);
  static const Color surfaceContainer = Color(0xFF1D2026);
  static const Color surfaceContainerLowest = Color(0xFF0B0E14);
  static const Color surfaceContainerLow = Color(0xFF191C22);
  static const Color surfaceContainerHigh = Color(0xFF272A31);
  static const Color surfaceBright = Color(0xFF363940);
  static const Color surfaceVariant = Color(0xFF32353C);

  // Tinta
  static const Color onSurface = Color(0xFFE1E2EB);
  static const Color onSurfaceVariant = Color(0xFFBAC9CC);
  static const Color onBackground = Color(0xFFE1E2EB);
  static const Color outline = Color(0xFF849396);
  static const Color outlineVariant = Color(0xFF3B494C);

  // Acentos semánticos (planos, saturados)
  static const Color primary = Color(0xFFC3F5FF);
  static const Color onPrimary = Color(0xFF00363D);
  static const Color primaryContainer = Color(0xFF00E5FF);
  static const Color onPrimaryContainer = Color(0xFF00626E);

  /// `secondary` (coral) — Duelo / rival / peligro.
  static const Color secondary = Color(0xFFFFB3AE);
  static const Color onSecondary = Color(0xFF68000B);
  static const Color secondaryContainer = Color(0xFF940B19);
  static const Color onSecondaryContainer = Color(0xFFFF9E98);

  /// `tertiary` (amarillo) — streaks / highlight.
  static const Color tertiary = Color(0xFFF4F400);
  static const Color onTertiary = Color(0xFF323200);
  static const Color tertiaryContainer = Color(0xFFD7D700);
  static const Color onTertiaryContainer = Color(0xFF5C5C00);

  /// `error` (coral claro) — errores de tipeo / derrota.
  static const Color error = Color(0xFFFFB4AB);
  static const Color onError = Color(0xFF690005);
  static const Color errorContainer = Color(0xFF93000A);
  static const Color onErrorContainer = Color(0xFFFFDAD6);

  static const Color stroke = Color(0xFF000000);
  static const Color shadow = Color(0xFF000000);

  static const Color bg = background;
  static const Color surfaceAlt = surfaceContainer;
  static const Color ink = onSurface;
  static const Color inkMuted = onSurfaceVariant;
  static const Color inkFaint = outline;
  static const Color primaryLight = primary;
  /// "Danger" = coral de error (familia `secondary`/`error` del diseño).
  static const Color danger = secondary;
  static const Color dangerLight = onSecondaryContainer;
  static const Color success = Color(0xFF4CAF50);
  static const Color idle = Color(0xFFFFC107);
}

/// Sombras duras *offset* (sin blur).
///
/// Útiles para widgets custom (Container/BoxDecoration) que no usan `Card`.
/// ```dart
/// Container(
///   decoration: BoxDecoration(
///     color: AppColors.surfaceContainer,
///     boxShadow: const [AppHardShadow.offset],
///     border: Border.all(color: AppColors.stroke, width: 4),
///   ),
/// )
/// ```
abstract final class AppHardShadow {
  /// Offset estándar 4px — estado de reposo.
  static const BoxShadow offset = BoxShadow(
    color: AppColors.shadow,
    offset: Offset(4, 4),
    blurRadius: 0,
  );
  /// Offset grande 8px — tarjetas hero.
  static const BoxShadow offsetLg = BoxShadow(
    color: AppColors.shadow,
    offset: Offset(8, 8),
    blurRadius: 0,
  );
  /// Offset 6px — cajas medianas.
  static const BoxShadow offsetMd = BoxShadow(
    color: AppColors.shadow,
    offset: Offset(6, 6),
    blurRadius: 0,
  );
  /// Sombra en cian eléctrico — palabra activa del gameplay (Sprint).
  static const BoxShadow offsetPrimary = BoxShadow(
    color: AppColors.primaryContainer,
    offset: Offset(8, 8),
    blurRadius: 0,
  );
  /// Sombra en coral — estados de Duelo/error.
  static const BoxShadow offsetDanger = BoxShadow(
    color: AppColors.secondary,
    offset: Offset(8, 8),
    blurRadius: 0,
  );
}
