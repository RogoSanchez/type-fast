import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../l10n/l10n.dart';

/// Estado vacío del listado de salas públicas.
class EmptyPublicRooms extends StatelessWidget {
  const EmptyPublicRooms({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          NeoBox(
            width: 96,
            height: 96,
            offset: 6,
            color: AppColors.surfaceContainer,
            alignment: Alignment.center,
            child: const Icon(
              Icons.meeting_room_outlined,
              size: 48,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            context.l10n.joinRoomEmptyPublicRooms,
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.joinRoomEmptyPublicRoomsHint,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}