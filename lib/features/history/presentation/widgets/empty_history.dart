import 'package:flutter/material.dart';
import 'package:type_fast/l10n/l10n.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';

/// Estado vacío del historial: aún no hay partidas jugadas.
class EmptyHistory extends StatelessWidget {
  const EmptyHistory({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.history, size: 48, color: AppColors.outline),
          const SizedBox(height: 16),
          NeoBox(
            color: AppColors.surfaceContainer,
            offset: 4,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  context.l10n.emptyHistoryTitle,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.emptyHistorySubtitle,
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