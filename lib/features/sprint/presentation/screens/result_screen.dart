import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:type_fast/l10n/l10n.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../core/widgets/neo_hero_text.dart';
import '../../../matchmaking/application/matchmaking_controller.dart';
import '../../../matchmaking/domain/entities/match_outcome.dart';
import '../../../matchmaking/domain/entities/player_state.dart';
import '../../application/match_result_controller.dart';
import '../widgets/result_podium_row.dart';
import '../widgets/stat_tile.dart';

/// Pantalla de resultado tras una partida (Sprint o Duelo), rediseñada según
/// `result/code.html`: título hero con sombra dura, caja de resumen, tarjeta
/// de estadísticas con tiles y podio en modo lista de N jugadores y un botón
/// de acción en coral.
class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen({super.key});

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  @override
  void initState() {
    super.initState();
    // Guardar en historial y premiar al ganador es responsabilidad del
    // controller, que además garantiza que ocurra una sola vez por partida.
    Future.microtask(
      () => ref.read(matchResultControllerProvider).saveResult(),
    );
    Future.microtask(
      () => ref.read(interstitialAdControllerProvider).showIfDue(),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Podio, ganador y métricas ya vienen calculados del provider.
    final result = ref.watch(matchResultViewProvider)!;
    final ranked = result.ranked;
    final winnerName = result.winnerName;
    final outcome = result.outcome;
    final myScore = result.myScore;
    final myWpm = result.myWpm;
    final myAccuracy = result.myAccuracy;
    final isDuel = result.isDuel;

    final scoreLabel = isDuel
        ? context.l10n.sprintResultHitsLabel
        : context.l10n.sprintResultWordsLabel;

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
                      _buildTitle(outcome),
                      const SizedBox(height: 16),
                      _buildSummary(winnerName ?? "", outcome),
                      const SizedBox(height: 28),
                      _buildPodiumCard(
                        ranked: ranked,
                        myUid: result.myUid,
                        scoreLabel: scoreLabel,
                        myScore: '$myScore',
                        myWpm: myWpm.toStringAsFixed(1),
                        accuracy: '${(myAccuracy * 100).round()}%',
                      ),
                      const SizedBox(height: 28),
                      NeoButton(
                        label: context.l10n.sprintResultBackToMenu,
                        icon: Icons.home,
                        expand: true,
                        backgroundColor: AppColors.secondary,
                        foregroundColor: AppColors.onSecondary,
                        onPressed: () {
                          ref
                              .read(matchmakingControllerProvider.notifier)
                              .reset();
                          context.go('/');
                        },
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

  Widget _buildTitle(MatchOutcome outcome) {
    final width = MediaQuery.sizeOf(context).width;
    final title = switch (outcome) {
      MatchOutcome.win => context.l10n.sprintResultVictoryTitle,
      MatchOutcome.draw => context.l10n.sprintResultDrawTitle,
      MatchOutcome.loss => context.l10n.sprintResultDefeatTitle,
    };
    final color = switch (outcome) {
      MatchOutcome.win => AppColors.primary,
      MatchOutcome.draw => AppColors.onSurfaceVariant,
      MatchOutcome.loss => AppColors.error,
    };
    return NeoHeroText(
      title,
      fontSize: width < 380 ? 40 : 52,
      color: color,
      shadow: 6,
    );
  }

  Widget _buildSummary(String user, MatchOutcome outcome) {
    final hero = switch (outcome) {
      MatchOutcome.win => context.l10n.sprintResultWonSummary,
      MatchOutcome.draw => context.l10n.sprintResultDrawSummary,
      MatchOutcome.loss => context.l10n.sprintResultLostSummary,
    };
    final userColor = switch (outcome) {
      MatchOutcome.win => AppColors.secondary,
      MatchOutcome.draw => AppColors.onSurfaceVariant,
      MatchOutcome.loss => AppColors.error,
    };
    return NeoBox(
      color: AppColors.surfaceContainer,
      offset: 4,
      borderWidth: 2,
      padding: const EdgeInsets.all(10),
      child: Text.rich(
        TextSpan(
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: AppColors.onSurfaceVariant,
          ),
          children: [
            TextSpan(text: '$hero '),
            TextSpan(
              text: user.toUpperCase(),
              style: TextStyle(
                color: userColor,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  /// Podio de N jugadores (quita el formato "TÚ vs RIVAL").
  ///
  /// Muestra mis estadísticas personales (score / WPM / precisión) y debajo el
  /// podio real en modo lista, destacando al jugador actual. Reutiliza los
  /// widgets de `presentation/widgets`.
  Widget _buildPodiumCard({
    required List<MapEntry<String, PlayerState>> ranked,
    required String myUid,
    required String scoreLabel,
    required String myScore,
    required String myWpm,
    required String accuracy,
  }) {
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < 300;

    return NeoBox(
      color: AppColors.surface,
      offset: 8,
      padding: EdgeInsets.all(narrow ? 8 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Mis estadísticas personales ───────────────────────────────
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              StatTile(
                label: scoreLabel,
                value: myScore,
                color: AppColors.primary,
                width: narrow ? (width - 100) / 1 : 95,
              ),
              StatTile(
                label: context.l10n.sprintResultWpmLabel,
                value: myWpm,
                color: AppColors.tertiary,
                width: narrow ? (width - 100) / 1 : 95,
              ),
              StatTile(
                label: context.l10n.sprintResultPrecisionLabel,
                value: accuracy,
                color: AppColors.onSurface,
                width: narrow ? (width - 100) / 1 : 95,
              ),
            ],
          ),
          const SizedBox(height: 20),
          // ── Podio en modo lista: todas las posiciones ordinales ───────
          for (var i = 0; i < ranked.length; i++)
            ResultPodiumRow(
              rank: i + 1,
              player: ranked[i].value,
              isMe: ranked[i].key == myUid,
            ),
        ],
      ),
    );
  }
}
