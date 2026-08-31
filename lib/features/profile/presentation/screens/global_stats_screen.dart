import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/l10n.dart';
import '../../../history/application/history_controller.dart';
import '../widgets/empty_stats.dart';
import '../widgets/global_stat_card.dart';

/// Estadísticas globales agregadas client-side a partir del historial local
/// (Hive). No requiere backend: total de partidas, % victorias, WPM promedio,
/// mejor WPM y precisión promedio.
class GlobalStatsScreen extends ConsumerWidget {
  const GlobalStatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // La agregación la hace `globalStatsProvider`, no el widget.
    final statsAsync = ref.watch(globalStatsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.globalStatsTitle)),
      body: statsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(context.l10n.globalStatsError(e))),
        data: (stats) {
          if (stats.totalGames == 0) {
            return const EmptyStats();
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: GlobalStatCard(
                      label: context.l10n.globalStatsTotalGames,
                      value: '${stats.totalGames}',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GlobalStatCard(
                      label: context.l10n.globalStatsWins,
                      value: '${stats.winRate.toStringAsFixed(0)}%',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: GlobalStatCard(
                      label: context.l10n.globalStatsAverageWpm,
                      value: stats.avgWpm.toStringAsFixed(1),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GlobalStatCard(
                      label: context.l10n.globalStatsBestWpm,
                      value: stats.bestWpm.toStringAsFixed(1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              GlobalStatCard(
                label: context.l10n.globalStatsAverageAccuracy,
                value: '${stats.avgAccuracy.toStringAsFixed(0)}%',
              ),
            ],
          );
        },
      ),
    );
  }

}
