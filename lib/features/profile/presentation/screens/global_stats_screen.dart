import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/l10n.dart';
import '../../../history/application/history_controller.dart';
import '../../../history/domain/entities/match_record.dart';
import '../widgets/empty_stats.dart';
import '../widgets/global_stat_card.dart';
import '../widgets/global_stats.dart';

/// Estadísticas globales agregadas client-side a partir del historial local
/// (Hive). No requiere backend: total de partidas, % victorias, WPM promedio,
/// mejor WPM y precisión promedio.
class GlobalStatsScreen extends ConsumerWidget {
  const GlobalStatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.globalStatsTitle)),
      body: historyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(context.l10n.globalStatsError(e))),
        data: (records) {
          if (records.isEmpty) {
            return const EmptyStats();
          }
          final stats = _computeStats(records);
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

  GlobalStats _computeStats(List<MatchRecord> records) {
    final total = records.length;
    final wins = records.where((r) => r.won).length;
    final totalWpm = records.fold<double>(0, (sum, r) => sum + r.wpm);
    final totalAccuracy =
        records.fold<double>(0, (sum, r) => sum + r.accuracy);
    var bestWpm = 0.0;
    for (final r in records) {
      if (r.wpm > bestWpm) bestWpm = r.wpm;
    }
    return GlobalStats(
      totalGames: total,
      winRate: total == 0 ? 0 : (wins / total) * 100,
      avgWpm: total == 0 ? 0 : totalWpm / total,
      bestWpm: bestWpm,
      avgAccuracy: total == 0 ? 0 : (totalAccuracy / total) * 100,
    );
  }
}
