import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/avatar_icon.dart';
import '../../../../core/widgets/neo_badge.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/room_player.dart';

/// Tarjeta de un jugador en el lobby (avatar, nombre, badges y estado).
class PlayerTile extends StatelessWidget {
  const PlayerTile({super.key, required this.player, required this.isMe});

  final RoomPlayer player;
  final bool isMe;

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
                      const SizedBox(width: 8),
                      NeoBadge(
                        label: context.l10n.lobbyHostBadge,
                        color: AppColors.primaryContainer,
                        foreground: AppColors.onPrimaryContainer,
                      ),
                    ],
                    if (isMe) ...[
                      const SizedBox(width: 8),
                      NeoBadge(
                        label: context.l10n.lobbyYouBadge,
                        color: AppColors.tertiary,
                        foreground: AppColors.onTertiary,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  ready
                      ? context.l10n.lobbyReadyStatus
                      : context.l10n.lobbyWaitingStatus,
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: ready
                        ? AppColors.success
                        : AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (ready)
            const Icon(Icons.check_circle, color: AppColors.success, size: 26)
          else
            const Icon(Icons.schedule, color: AppColors.onSurfaceVariant),
        ],
      ),
    );
  }
}