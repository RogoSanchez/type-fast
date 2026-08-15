import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Contenedor "sticker" con borde negro puro y sombra dura sin blur,
/// pieza base del sistema **Overdrive Mono** (neo-brutalismo).
///
/// `offset` controla el tamaño de la sombra (reposo 4px, hero 8px).
/// `NeoModeHeader` y `NeoStatTile` dependen de `NeoBox`, por eso viven
/// en este mismo archivo.
class NeoBox extends StatelessWidget {
  const NeoBox({
    super.key,
    required this.child,
    this.color = AppColors.surface,
    this.offset = 4,
    this.borderWidth = 4,
    this.borderColor = AppColors.stroke,
    this.shadowColor,
    this.padding,
    this.width,
    this.height,
    this.alignment,
  });

  final Widget child;
  final Color color;
  final double offset;
  final double borderWidth;
  final Color borderColor;
  final Color? shadowColor;
  final EdgeInsets? padding;
  final double? width;
  final double? height;
  final AlignmentGeometry? alignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      alignment: alignment,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: [
          if (offset > 0)
            BoxShadow(
              color: shadowColor ?? AppColors.shadow,
              offset: Offset(offset, offset),
              blurRadius: 0,
            ),
        ],
      ),
      child: child,
    );
  }
}

/// Cabecera de modo reutilizable: chapa rellena con el acento del modo
/// (cian = Sprint, coral = Duelo) y descripción en mono.
///
/// Usada en `create_room_screen` y `join_room_screen` para presentar el modo
/// elegido con el mismo lenguaje visual.
class NeoModeHeader extends StatelessWidget {
  const NeoModeHeader({
    super.key,
    required this.isDuel,
    this.title,
    this.description,
  });

  final bool isDuel;
  final String? title;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final accent = isDuel ? AppColors.secondary : AppColors.primaryContainer;
    final foreground = isDuel ? AppColors.onSecondary : AppColors.onPrimaryContainer;
    final resolvedTitle =
        title ?? (isDuel ? 'Duelo traducción' : 'Sprint');
    final resolvedDescription = description ??
        (isDuel
            ? 'Mira la palabra y escribe su traducción al idioma contrario.'
            : 'Completa el máximo de palabras en un minuto.');

    return NeoBox(
      color: accent,
      offset: 6,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.shadow,
              border: Border.all(color: AppColors.stroke, width: 2),
            ),
            child: Icon(
              isDuel ? Icons.sports_kabaddi : Icons.bolt,
              color: accent,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resolvedTitle.toUpperCase(),
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                    color: foreground,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  resolvedDescription.toUpperCase(),
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 11,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                    color: foreground.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tarjeta pequeña de estadística con label-mono y valor destacado.
class NeoStatTile extends StatelessWidget {
  const NeoStatTile({
    super.key,
    required this.label,
    required this.value,
    this.valueColor = AppColors.onSurface,
    this.width,
  });

  final String label;
  final String value;
  final Color valueColor;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return NeoBox(
      color: AppColors.surface,
      offset: 4,
      width: width,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
