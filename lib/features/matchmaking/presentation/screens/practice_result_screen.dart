import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../core/widgets/neo_hero_text.dart';
import '../../../../l10n/l10n.dart';
import '../../../duel/application/duel_controller.dart';
import '../../../sprint/application/sprint_controller.dart';
import '../../../sprint/presentation/widgets/stat_tile.dart';
import '../../application/practice_config.dart';
import '../../domain/entities/game_mode.dart';

/// Resultado de una sesión de práctica (un jugador, sin red).
///
/// Muestra las estadísticas locales del controlador y permite repetir la
/// práctica con la misma configuración o volver al menú. NO escribe en
/// Firebase ni en el historial.
class PracticeResultScreen extends ConsumerWidget {
  const PracticeResultScreen({super.key, this.args});

  final PracticeRouteArgs? args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = args?.mode ?? GameMode.sprint;
    final isDuel = mode == GameMode.duel;

    // Lectura de las estadísticas del controlador correspondiente.
    final int score;
    final double wpm;
    final double accuracy;
    if (isDuel) {
      final game = ref.watch(duelControllerProvider);
      score = game.score;
      wpm = game.wpm;
      accuracy = game.accuracy;
    } else {
      final game = ref.watch(sprintControllerProvider);
      score = game.currentWordIndex;
      wpm = game.wpm;
      accuracy = game.accuracy;
    }

    final scoreLabel = isDuel
      ? context.l10n.practiceResultScoreHitsLabel
      : context.l10n.practiceResultScoreWordsLabel;
    final accent = isDuel ? AppColors.secondary : AppColors.primaryContainer;
    final accentForeground =
        isDuel ? AppColors.onSecondary : AppColors.onPrimaryContainer;
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < 300;

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: ColoredBox(color: AppColors.background)),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      NeoHeroText(
                        context.l10n.practiceResultGoodPractice,
                        fontSize: 42,
                        color: AppColors.primary,
                        shadow: 6,
                      ),
                      const SizedBox(height: 20),
                      NeoBox(
                        color: AppColors.surface,
                        offset: 8,
                        padding: const EdgeInsets.all(12),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            StatTile(
                              label: scoreLabel,
                              value: '$score',
                              color: accent,
                              width: narrow ? width - 96 : 100,
                            ),
                            StatTile(
                              label: context.l10n.practiceResultWpmLabel,
                              value: wpm.toStringAsFixed(1),
                              color: AppColors.tertiary,
                              width: narrow ? width - 96 : 100,
                            ),
                            StatTile(
                              label: context.l10n.practiceResultAccuracyLabel,
                              value: '${(accuracy * 100).round()}%',
                              color: AppColors.onSurface,
                              width: narrow ? width - 96 : 100,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      NeoButton(
                        label: context.l10n.practiceResultPlayAgain,
                        icon: Icons.replay,
                        expand: true,
                        backgroundColor: accent,
                        foregroundColor: accentForeground,
                        onPressed: () =>
                            context.go('/practice', extra: args),
                      ),
                      const SizedBox(height: 16),
                      NeoButton(
                        label: context.l10n.practiceResultBackToMenu,
                        icon: Icons.home,
                        expand: true,
                        backgroundColor: AppColors.surface,
                        foregroundColor: AppColors.onSurface,
                        onPressed: () => context.go('/'),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}