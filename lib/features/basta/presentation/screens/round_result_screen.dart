import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../core/widgets/neo_hero_text.dart';
import '../../../../l10n/l10n.dart';
import '../../../matchmaking/application/matchmaking_controller.dart';
import '../../../matchmaking/application/practice_config.dart';
import '../../../matchmaking/domain/entities/game_mode.dart';
import '../../../matchmaking/domain/entities/match.dart';
import '../../../matchmaking/domain/entities/room_player.dart';
import '../../../matchmaking/presentation/widgets/player_tile.dart';
import '../../application/basta_controller.dart';
import '../../application/basta_defaults.dart';

/// Vista de la fase [BastaPhase.results]: el ÚNICO podio de la partida, con
/// los puntos ACTUALES de cada jugador (solo el total; sin desglose) y el
/// estado de "Listo" reutilizando [PlayerTile] del lobby.
///
/// El comportamiento cambia según la ronda y el rol:
/// - **Ronda intermedia**: mecánica de "Listo". Los no-host marcan "Listo"
///   ([BastaController.markReady]); el **host**, cuando TODOS los demás jugadores
///   están listos, arranca la siguiente ronda ([BastaController.nextRound]).
/// - **Última ronda**: sin "Listo" ni esperas. El host cierra la partida
///   ([BastaController.closeMatch], sin esperar a nadie); los clientes vuelven
///   al menú solos desde aquí. En cualquier caso la pantalla sale al menú.
/// - Práctica: "Jugar de nuevo" (reset + start) y "Volver al menú".
class RoundResultScreen extends ConsumerWidget {
  const RoundResultScreen({super.key, this.practiceConfig});

  /// Configuración de la práctica local (para el "Jugar de nuevo").
  final PracticeConfig? practiceConfig;

  // '—' es un símbolo, no requiere traducción.
  static const _emptyWord = '—';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(bastaControllerProvider);
    final isPractice = state.isPractice;
    // En práctica no hay nodo en red: se evita mirar un match online previo.
    final match = isPractice ? null : ref.watch(activeMatchProvider).value;
    final bMatch = match is BastaMatch ? match : null;
    final myUid = ref.watch(currentUserProvider).value?.id;
    final myName = ref.watch(currentUserProvider).value?.displayName ?? '';

    // La partida terminó (el host la cerró con closeMatch): todos vuelven al
    // inicio. En práctica `finished` se usa para mostrar el podio con sus
    // botones de "Jugar de nuevo"/"Volver al menú".
    ref.listen(bastaControllerProvider.select((s) => s.finished),
        (previous, next) {
      if (next && !isPractice) context.go('/');
    });

    // Puntos ACTUALES de cada jugador (un solo número, sin desglose): el
    // marcador ya acumulado + la ronda en curso. En práctica, al terminar la
    // única ronda (`finished`), el acumulado ya lo incluye todo.
    int pointsOf(String uid) => state.finished
        ? (state.scores[uid] ?? 0)
        : (state.scores[uid] ?? 0) + (state.score?.totalByPlayer[uid] ?? 0);

    // Uids del podio: TODOS los jugadores del nodo (y quien haya respondido).
    final podiumUids = isPractice
        ? <String>{myUid ?? 'local'}
        : <String>{...?bMatch?.players.keys, ...?bMatch?.answers.keys};
    final rankedUids = podiumUids.toList()
      ..sort((a, b) => pointsOf(b).compareTo(pointsOf(a)));

    // Otros jugadores de la partida que deben marcar "Listo" para que el host
    // pueda avanzar de ronda o cerrar la partida. Se espera a TODOS los de
    // `players` (no solo a los que tengan respuestas visibles: el host puede
    // corregir más rápido que la propagación de respuestas del resto). Solo
    // importa en el host (los no-host solo marcan su propio Listo). En
    // práctica no hay a quién esperar.
    final othersPending = (!state.isHost || isPractice || bMatch == null || myUid == null)
        ? const <String>[]
        : bMatch.players.keys.where((u) => u != myUid).toList();
    final othersReadyCount = othersPending.where(state.ready.contains).length;
    final allOthersReady = othersPending.every(state.ready.contains);
    final myReady = myUid != null && state.ready.contains(myUid);
    // Última ronda: el host cierra la partida, no arranca otra.
    final lastRound = state.currentRound >= state.totalRounds;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 4),
        NeoHeroText(
          context.l10n.bastaResultTitle,
          fontSize: 34,
          color: AppColors.primaryContainer,
          shadow: 6,
        ),
        if (!isPractice) ...[
          const SizedBox(height: 6),
          Text(
            context.l10n.bastaRoundLabel(state.currentRound, state.totalRounds),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 13,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 20),
        if (rankedUids.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              _emptyWord,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 14,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
        for (final uid in rankedUids) ...[
          Row(
            children: [
              Expanded(
                child: PlayerTile(
                  player: RoomPlayer(
                    uid: uid,
                    displayName: bMatch?.players[uid]?.displayName.isNotEmpty == true
                        ? bMatch!.players[uid]!.displayName
                        : (uid == myUid ? myName : uid),
                    // Reutiliza el badge de host/“Tú” del lobby.
                    isHost: state.isHost && uid == myUid,
                    // En práctica la única ronda ya acabó: se muestra "Listo".
                    ready: isPractice || state.ready.contains(uid),
                  ),
                  isMe: uid == myUid,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                context.l10n.bastaScorePoints(pointsOf(uid)),
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.tertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 12),
        if (isPractice) ...[
          NeoButton(
            label: context.l10n.practiceResultPlayAgain,
            icon: Icons.replay,
            expand: true,
            onPressed: () => _restartPractice(ref),
          ),
          const SizedBox(height: 10),
          NeoButton(
            label: context.l10n.practiceResultBackToMenu,
            icon: Icons.home,
            expand: true,
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.onSurface,
            onPressed: () => context.go('/'),
          ),
        ] else if (lastRound) ...[
          // ÚLTIMA ronda: no hay "Listo" ni esperas. El host cierra la partida
          // (finishBastaMatch + vuelta al inicio vía `finished`); los clientes
          // vuelven al menú solos desde aquí.
          NeoButton(
            label: context.l10n.bastaResultBackHome,
            icon: Icons.home,
            expand: true,
            backgroundColor: AppColors.secondary,
            foregroundColor: AppColors.onSecondary,
            onPressed: state.isHost
                ? () => ref.read(bastaControllerProvider.notifier).closeMatch()
                : () => context.go('/'),
          ),
        ] else if (state.isHost) ...[
          // Podio del HOST (ronda intermedia): ve quién marcó "Listo" y, cuando
          // TODOS los demás jugadores están listos, arranca la siguiente ronda.
          if (othersPending.isNotEmpty && !allOthersReady)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Text(
                context.l10n.bastaResultWaitingOthers(
                  othersReadyCount,
                  othersPending.length,
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
          NeoButton(
            label: context.l10n.bastaResultNextRound,
            icon: Icons.refresh,
            expand: true,
            backgroundColor: AppColors.secondary,
            foregroundColor: AppColors.onSecondary,
            onPressed: allOthersReady
                ? () =>
                    ref.read(bastaControllerProvider.notifier).nextRound()
                : null,
          ),
        ] else if (myReady) ...[
          // Ya marqué Listo: señal de semáforo y espera al host (que cierre la
          // última ronda o arranque la siguiente; si cerró, esta pantalla
          // vuelve al inicio automáticamente).
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.check_circle,
                  size: 18,
                  color: AppColors.tertiary,
                ),
                const SizedBox(width: 10),
                Text(
                  context.l10n.bastaResultReadyDone,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: AppColors.tertiary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.outline,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  context.l10n.bastaResultWaitingHost,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          NeoButton(
            label: context.l10n.bastaResultMarkReady,
            icon: Icons.check,
            expand: true,
            onPressed: () =>
                ref.read(bastaControllerProvider.notifier).markReady(),
          ),
        ],
        const SizedBox(height: 16),
      ],
    );
  }

  void _restartPractice(WidgetRef ref) {
    final notifier = ref.read(bastaControllerProvider.notifier);
    notifier.reset();
    final cfg = practiceConfig ?? PracticeConfig.forMode(GameMode.basta);
    notifier.start(
      buildPracticeBastaMatch(
        durationSeconds: cfg.timerSeconds,
        categories: cfg.categories,
      ),
      isHost: true,
    );
  }
}
