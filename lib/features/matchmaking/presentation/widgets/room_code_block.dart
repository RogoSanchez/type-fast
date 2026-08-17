import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../l10n/l10n.dart';

/// Bloque amarillo con el código de la sala (rotado ligeramente).
class RoomCodeBlock extends StatelessWidget {
  const RoomCodeBlock({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Transform.rotate(
        angle: 0.03,
        child: NeoBox(
          color: AppColors.tertiary,
          offset: 8,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
          child: Text(
            context.l10n.lobbyRoomCode(code.toUpperCase()),
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
              height: 1,
              color: AppColors.onTertiary,
            ),
          ),
        ),
      ),
    );
  }
}