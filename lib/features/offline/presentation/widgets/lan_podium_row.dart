import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/avatar_icon.dart';
import '../../application/lan_result_view.dart';

/// Fila de una posición en el podio LAN (de `code.html`): sello `Nº`,
/// `AvatarIcon` real, nombre (+👑 solo 1º) y subtítulo (`WPM · errores`,
/// oculto en Basta donde solo hay puntos).
///
/// Acentos: 1º amarillo, 2º coral, 3º cian, resto gris; filas ≥4º con opacidad.
/// Sin lógica: el orden viene de `lanResultViewProvider`.
class LanPodiumRow extends StatelessWidget {
  const LanPodiumRow({
    super.key,
    required this.rank,
    required this.entry,
    required this.subtitle,
  });

  final int rank;
  final LanPodiumEntry entry;

  /// Subtítulo ya formateado (`wpm WPM · errores`) o `null` en Basta.
  final String? subtitle;

  /// Acentos de las 3 primeras posiciones + gris para el resto.
  static const _rankAccents = [
    AppColors.tertiary,
    AppColors.secondary,
    AppColors.primaryContainer,
  ];

  Color _accentOf(int r) => r <= 3 ? _rankAccents[r - 1] : AppColors.outline;

  @override
  Widget build(BuildContext context) {
    final accent = _accentOf(rank);
    final faded = rank >= 4;

    final row = Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        border: Border.all(
          color: rank == 1 ? AppColors.tertiary : AppColors.stroke,
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            offset: Offset(2, 2),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          // ── Sello de posición ──────────────────────────────────────
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: accent,
              border: Border.all(color: AppColors.stroke),
            ),
            alignment: Alignment.center,
            child: Text(
              '$rankº',
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: AppColors.stroke,
              ),
            ),
          ),
          const SizedBox(width: 10),
          // ── Avatar real ────────────────────────────────────────────
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHigh,
              border: Border.all(color: AppColors.stroke),
            ),
            alignment: Alignment.center,
            child: AvatarIcon(avatarId: entry.avatarId, size: 22),
          ),
          const SizedBox(width: 10),
          // ── Nombre + subtítulo ─────────────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 14,
                          fontWeight:
                              rank == 1 ? FontWeight.w900 : FontWeight.w700,
                          color: faded
                              ? AppColors.onSurfaceVariant
                              : AppColors.onSurface,
                        ),
                      ),
                    ),
                    if (rank == 1)
                      const Padding(
                        padding: EdgeInsets.only(left: 4),
                        child: Icon(
                          Icons.emoji_events,
                          size: 14,
                          color: AppColors.tertiary,
                        ),
                      ),
                  ],
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          // ── Marcador ───────────────────────────────────────────────
          Text(
            '${entry.score}',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: rank == 1
                  ? AppColors.tertiary
                  : faded
                      ? AppColors.onSurfaceVariant
                      : AppColors.onSurface,
            ),
          ),
        ],
      ),
    );
    if (!faded) return row;
    return Opacity(opacity: 0.85, child: row);
  }
}
