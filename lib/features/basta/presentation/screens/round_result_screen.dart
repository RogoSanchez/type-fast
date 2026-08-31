import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../core/widgets/neo_hero_text.dart';
import '../../../../l10n/l10n.dart';
import '../../../matchmaking/application/practice_config.dart';
import '../../../matchmaking/domain/entities/game_mode.dart';
import '../../../matchmaking/domain/entities/room_player.dart';
import '../../../matchmaking/presentation/widgets/player_tile.dart';
import '../../application/basta_controller.dart';
import '../../application/basta_podium.dart';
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
    // Podio, nombres, quórum de "Listo" y última ronda ya vienen resueltos
    // para los tres transportes (práctica, LAN y online).
    final podium = ref.watch(bastaPodiumProvider);
    final isPractice = podium.isPractice;
    final isLan = podium.isLan;
    final othersReadyCount = podium.othersReadyCount;
    final othersPendingLength = podium.othersPendingCount;
    final allOthersReady = podium.allOthersReady;
    final myReady = podium.myReady;
    final lastRound = podium.lastRound;

    // La partida terminó (el host la cerró con closeMatch): todos vuelven al
    // inicio. En práctica `finished` se usa para mostrar el podio con sus
    // botones de "Jugar de nuevo"/"Volver al menú".
    ref.listen(bastaControllerProvider.select((s) => s.finished),
        (previous, next) {
      if (next && !isPractice && !isLan) context.go('/');
      if (next && isLan) {
        // En LAN basta no navegamos a '/', el podio queda visible con botón Volver
      }
      if (next && previous == false) {
        ref.read(interstitialAdControllerProvider).showIfDue();
        // Monedas por ganar, solo en online: la práctica no tiene rival real,
        // y en LAN premia `LanResultScreen` (a donde navega `BastaScreen`),
        // que si no cobraría el premio dos veces. En empate cobran todos los
        // jugadores del primer puesto.
        //
        // `winnerIds` se calcula sobre el estado fresco (el capturado en el
        // build aún no lo tiene).
        if (!isPractice && !isLan) {
          ref.read(coinsControllerProvider).awardWinIfInWinnerSet(
                winnerIds: ref.read(bastaPodiumProvider).winnerIds,
                localId: podium.myId,
              );
        }
      }
    });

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
        if (podium.entries.isEmpty)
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
        for (final entry in podium.entries) ...[
          PlayerTile(
            player: RoomPlayer(
              uid: entry.id,
              displayName: entry.displayName,
              avatarId: entry.avatarId,
              // Reutiliza el badge de host/”Tú” del lobby.
              isHost: entry.isHost,
              ready: entry.ready,
            ),
            isMe: entry.isMe,
            points: entry.points,
            isWinner: lastRound && podium.winnerIds.contains(entry.id),
          ),
        ],
        if (lastRound && podium.winnerIds.length > 1) ...[
          const SizedBox(height: 4),
          Text(
            context.l10n.bastaResultDrawLabel,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
              color: AppColors.onSurfaceVariant,
            ),
          ),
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
          if (othersPendingLength > 0 && !allOthersReady)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Text(
                context.l10n.bastaResultWaitingOthers(
                  othersReadyCount,
                  othersPendingLength,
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
