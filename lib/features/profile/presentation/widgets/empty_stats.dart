import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';

/// Estado vacío de estadísticas globales: aún no hay partidas guardadas.

class EmptyStats extends StatelessWidget {
  const EmptyStats({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.insights_outlined,
            size: 48,
            color: AppColors.outline,
          ),
          const SizedBox(height: 16),
          NeoBox(
            color: AppColors.surfaceContainer,
            offset: 4,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text(
                  'Aún no tienes partidas.',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tus estadísticas aparecerán aquí tras tu primera partida.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.onSurfaceVariant,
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
