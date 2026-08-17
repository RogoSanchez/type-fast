import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:type_fast/l10n/l10n.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../core/widgets/neo_hero_text.dart';
import '../../../duel/application/duel_controller.dart';
import '../../../history/domain/entities/match_record.dart';
import '../../../matchmaking/application/matchmaking_controller.dart';
import '../../../matchmaking/domain/entities/game_mode.dart';
import '../../../matchmaking/domain/entities/match.dart';
import '../../../matchmaking/domain/entities/player_state.dart';
import '../../application/sprint_controller.dart';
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
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_saveToHistory);
  }

  Future<void> _saveToHistory() async {
    if (_saved) return;
    _saved = true;

    final match = ref.read(activeMatchProvider).value;
    final user = ref.read(currentUserProvider).value;
    if (match == null || user == null) return;

    final mode = match.mode;
    final isDuel = mode == GameMode.duel;
    final game = isDuel
        ? ref.read(duelControllerProvider)
        : ref.read(sprintControllerProvider);

    final score = isDuel
        ? (game as DuelState).score
        : (game as SprintState).currentWordIndex;
    final wpm = game is DuelState ? game.wpm : (game as SprintState).wpm;
    final accuracy = game is DuelState
        ? game.accuracy
        : (game as SprintState).accuracy;

    final won = _isWinner(match, user.id, isDuel: isDuel);

    await ref
        .read(historyRepositoryProvider)
        .add(
          MatchRecord(
            matchId: match.matchId,
            mode: mode,
            won: won,
            score: score,
            wpm: wpm,
            accuracy: accuracy,
            playedAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
  }

  bool _isWinner(Match match, String userId, {required bool isDuel}) {
    if (match.winnerId != null) return match.winnerId == userId;
    final ranked = _rankedPlayers(match, isDuel: isDuel);
    if (ranked.isEmpty) return false;
    return ranked.first.key == userId;
  }

  /// Ordena a TODOS los jugadores (podio): mayor `score` primero; en duelo,
  /// empate por menos `skips` y luego mayor WPM; en sprint por mayor WPM.
  ///
  /// Devuelve la lista ordenada para poder renderizar el podio de N jugadores.
  List<MapEntry<String, PlayerState>> _rankedPlayers(
    Match match, {
    required bool isDuel,
  }) {
    final ranked = match.players.entries.toList();
    ranked.sort((a, b) {
      final aScore = a.value.score;
      final bScore = b.value.score;
      if (aScore != bScore) return bScore.compareTo(aScore);
      if (isDuel) {
        final aSkips = a.value.skips;
        final bSkips = b.value.skips;
        if (aSkips != bSkips) return aSkips.compareTo(bSkips);
      }
      return b.value.wpm.compareTo(a.value.wpm);
    });
    return ranked;
  }

  @override
  Widget build(BuildContext context) {
    final match = ref.watch(activeMatchProvider).value;
    final user = ref.watch(currentUserProvider).value;
    final mode = match?.mode ?? GameMode.sprint;
    final isDuel = mode == GameMode.duel;
    final game = isDuel
        ? ref.watch(duelControllerProvider)
        : ref.watch(sprintControllerProvider);

    List<MapEntry<String, PlayerState>> ranked = const [];
    if (match != null && user != null) {
      ranked = _rankedPlayers(match, isDuel: isDuel);
    }

    // El ganador del podio (nombre), para el resumen textual.
    final winnerName = ranked.isEmpty ? null : ranked.first.value.displayName;

    final won = match == null || user == null
        ? false
        : _isWinner(match, user.id, isDuel: isDuel);
    final myScore = isDuel
        ? (game as DuelState).score
        : (game as SprintState).currentWordIndex;
    final myWpm = (game as dynamic).wpm;
    final myAccuracy = (game as dynamic).accuracy;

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
                      _buildTitle(won),
                      const SizedBox(height: 16),
                      _buildSummary(winnerName ?? "", won),
                      const SizedBox(height: 28),
                      _buildPodiumCard(
                        ranked: ranked,
                        myUid: user?.id ?? '',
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

  Widget _buildTitle(bool won) {
    final width = MediaQuery.sizeOf(context).width;
    return NeoHeroText(
      won
          ? context.l10n.sprintResultVictoryTitle
          : context.l10n.sprintResultDefeatTitle,
      fontSize: width < 380 ? 40 : 52,
      color: won ? AppColors.primary : AppColors.error,
      shadow: 6,
    );
  }

  Widget _buildSummary(String winner, bool won) {
    final hero = won
        ? context.l10n.sprintResultWonSummary
        : context.l10n.sprintResultLostSummary;
    // final tail = won ? '. ESTÁS ON FIRE.' : '. EL RIVAL MANDA.';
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
              text: winner.toUpperCase(),
              style: TextStyle(
                color: won ? AppColors.secondary : AppColors.error,
                fontWeight: FontWeight.w800,
              ),
            ),
            // TextSpan(text: tail),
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
