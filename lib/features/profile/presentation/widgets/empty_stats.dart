import 'package:flutter/material.dart';

/// Estado vacío de estadísticas globales: aún no hay partidas guardadas.
class EmptyStats extends StatelessWidget {
  const EmptyStats({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.insights_outlined,
              size: 48, color: Colors.white24),
          const SizedBox(height: 12),
          Text(
            'Aún no tienes partidas.',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: Colors.white54),
          ),
          const SizedBox(height: 4),
          Text(
            'Tus estadísticas aparecerán aquí tras tu primera partida.',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: Colors.white38, fontSize: 13),
          ),
        ],
      ),
    );
  }
}