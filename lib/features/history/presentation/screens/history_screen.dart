import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:type_fast/core/widgets/neo_box.dart';
import 'package:type_fast/l10n/l10n.dart';

import '../../../../core/theme/app_colors.dart';
import '../../application/history_controller.dart';
import '../widgets/empty_history.dart';
import '../widgets/match_card.dart';

/// Historial de partidas, rediseñado según `history/code.html`: título
/// `HISTORIAL` en display-hero y rejilla de tarjetas "sticker" con badge de
/// modo, fecha, icono de victoria/derrota y 3 estadísticas, dentro del tab
/// del shell.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: historyAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primaryContainer),
        ),
        error: (e, _) => Center(
          child: Text(
            context.l10n.historyError(e),
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              color: AppColors.error,
            ),
          ),
        ),
        data: (records) {
          if (records.isEmpty) return const EmptyHistory();
          return SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                      const SizedBox(height: 8),

                NeoBox(
                  color: const Color.fromARGB(255, 27, 26, 25),
                  offset: 6,
                  padding: const EdgeInsets.all(24),
                  width: double.infinity,
                  child: Column(
                    children: [

                      Text(
                        context.l10n.historyTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.onSurface,
                        ),
                      ),
                      
                  
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                const SizedBox(height: 20),
                for (var i = 0; i < records.length; i++) ...[
                  MatchCard(record: records[i]),
                  if (i < records.length - 1) const SizedBox(height: 20),
                ],
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }
}
