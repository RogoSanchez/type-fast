import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_background.dart';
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
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(context.l10n.globalStatsTitle)),
      body: statsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primaryContainer),
        ),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              context.l10n.globalStatsError(e),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                color: AppColors.error,
              ),
            ),
          ),
        ),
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
                      valueColor: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlobalStatCard(
                      label: context.l10n.globalStatsWins,
                      value: '${stats.winRate.toStringAsFixed(0)}%',
                      valueColor: AppColors.tertiary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: GlobalStatCard(
                      label: context.l10n.globalStatsAverageWpm,
                      value: stats.avgWpm.toStringAsFixed(1),
                      valueColor: AppColors.primaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlobalStatCard(
                      label: context.l10n.globalStatsBestWpm,
                      value: stats.bestWpm.toStringAsFixed(1),
                      valueColor: AppColors.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GlobalStatCard(
                label: context.l10n.globalStatsAverageAccuracy,
                value: '${stats.avgAccuracy.toStringAsFixed(0)}%',
                valueColor: AppColors.success,
              ),
            ],
          );
        },
      ),
    );
  }
}
