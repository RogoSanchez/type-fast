import 'package:flutter/material.dart';
import 'package:type_fast/l10n/l10n.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/avatar_icon.dart';
import '../../../../core/widgets/neo_bar.dart';
import '../../../matchmaking/domain/entities/player_state.dart';

/// Fila de un rival en la clasificación en vivo (name + % + barra de progreso).
class LiveOpponentRow extends StatelessWidget {
  const LiveOpponentRow({super.key, required this.player, required this.name});

  final PlayerState player;
  final String name;

  @override
  Widget build(BuildContext context) {
    final pct = (player.progress * 100).round();
    return Column(
      children: [
        Row(
          children: [
            AvatarIcon(avatarId: null, size: 16),
            const SizedBox(width: 6),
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
              context.l10n.liveOpponentRowPercent(pct),
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.secondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        NeoBar(
          progress: player.progress,
          fillColor: AppColors.secondary,
          height: 14,
        ),
      ],
    );
  }
}
