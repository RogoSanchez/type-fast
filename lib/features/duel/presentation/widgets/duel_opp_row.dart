import 'package:flutter/material.dart';
import 'package:type_fast/l10n/l10n.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/avatar_icon.dart';
import '../../../matchmaking/domain/entities/player_state.dart';

/// Fila de un rival en la clasificación en vivo del modo Duelo.
class DuelOppRow extends StatelessWidget {
  const DuelOppRow({super.key, required this.player, required this.name});

  final PlayerState player;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.stroke, width: 2),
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
          AvatarIcon(avatarId: null, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
          ),
          Text(
            context.l10n.duelOppRowPoints(player.score),
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.tertiary,
            ),
          ),
        ],
      ),
    );
  }
}