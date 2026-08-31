import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/avatar_icon.dart';
import '../../../../core/widgets/neo_badge.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/room_player.dart';

/// Tarjeta de un jugador en el lobby (avatar, nombre, badges y estado).
class PlayerTile extends StatelessWidget {
  const PlayerTile({
    super.key,
    required this.player,
    required this.isMe,
    this.points,
    this.isWinner = false,
  });

  final RoomPlayer player;
  final bool isMe;

  /// Puntos a mostrar dentro del tile (solo se usa en el podio de resultados).
  final int? points;

  /// Indica si el jugador es el ganador (muestra un trofeo).
  final bool isWinner;

  @override
  Widget build(BuildContext context) {
    final ready = player.ready;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.stroke, width: 4),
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
          NeoBox(
            width: 40,
            height: 40,
            color: AppColors.surfaceContainer,
            offset: 0,
            borderWidth: 2,
            alignment: Alignment.center,
            child: AvatarIcon(avatarId: player.avatarId, size: 30),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (isWinner)
                      const Icon(
                        Icons.emoji_events,
                        size: 20,
                        color: AppColors.tertiary,
                      ),
                    if (isWinner) const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        player.displayName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface,
                        ),
                      ),
                    ),
                    if (player.isHost) ...[
                      const SizedBox(width: 6),
                      NeoBadge(
                        label: context.l10n.lobbyHostBadge,
                        color: AppColors.primaryContainer,
                        foreground: AppColors.onPrimaryContainer,
                        fontSize: 10,
                        borderWidth: 1.5,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                      ),
                    ],
                    if (isMe) ...[
                      const SizedBox(width: 6),
                      NeoBadge(
                        label: context.l10n.lobbyYouBadge,
                        color: AppColors.tertiary,
                        foreground: AppColors.onTertiary,
                        fontSize: 10,
                        borderWidth: 1.5,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                
              ],
            ),
          ),
          if (ready)
                  Transform.rotate(
                    angle: -0.05,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        border: Border.all(color: AppColors.stroke, width: 2),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.shadow,
                            offset: Offset(2, 2),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: Text(
                        context.l10n.lobbyReadyStatus.toUpperCase(),
                        style: const TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                          color: AppColors.background,
                        ),
                      ),
                    ),
                  )
                else
                  Text(
                    context.l10n.lobbyWaitingStatus,
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
          if (points != null) ...[
            const SizedBox(width: 8),
            Text(
              '$points',
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.tertiary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}