import 'package:flutter/material.dart';
import 'package:type_fast/l10n/l10n.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../matchmaking/domain/entities/player_state.dart';

/// Fila de una posición en el podio del resultado (modo lista).
///
/// Sello numérico brutalista (caja negra con número en mono itálico y sombra
/// dura comic) + nombre + marcador. Sin emojis: las primeras 3 posiciones
/// llevan el sello relleno con el acento de cada medalla virtual.
class ResultPodiumRow extends StatelessWidget {
  const ResultPodiumRow({
    super.key,
    required this.rank,
    required this.player,
    required this.isMe,
  });

  final int rank;
  final PlayerState player;
  final bool isMe;

  /// Acentos de las 3 primeras posiciones (oro=cian, plata=coral, bronce=verde).
  static const _rankAccents = [
    AppColors.primary,
    AppColors.secondary,
    AppColors.tertiary,
  ];

  /// Acento de la fila, o `null` para posiciones fuera del podio.
  Color? _accentOf(int r) => r <= 3 ? _rankAccents[r - 1] : null;

  @override
  Widget build(BuildContext context) {
    final accent = _accentOf(rank);
    final stampColor = accent ?? AppColors.shadow;
    final stampForeground = accent != null
        ? AppColors.background
        : AppColors.primaryContainer;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isMe ? AppColors.primaryContainer : AppColors.surface,
        border: Border.all(color: AppColors.stroke, width: isMe ? 4 : 3),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            offset: Offset(4, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          // ── Sello numérico de la posición ────────────────────────────
          SizedBox(
            width: 52,
            height: 52,
            child: NeoBox(
              color: stampColor,
              offset: 3,
              borderWidth: 3,
              alignment: Alignment.center,
              child: Text(
                '$rank',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  fontStyle: FontStyle.italic,
                  color: stampForeground,
                  shadows: [
                    Shadow(
                      color: AppColors.shadow,
                      offset: Offset(2, 2),
                      blurRadius: 0,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // ── Nombre + WPM ─────────────────────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  player.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    fontStyle: FontStyle.italic,
                    color: isMe
                        ? AppColors.onPrimaryContainer
                        : AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
              ],
            ),
          ),
          // ── Marcador ─────────────────────────────────────────────────
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${player.score}',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: isMe
                      ? AppColors.onPrimaryContainer
                      : AppColors.tertiary,
                ),
              ),
              Text(
                context.l10n.resultPodiumRowPoints,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
