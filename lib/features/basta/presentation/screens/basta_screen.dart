import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_background.dart';
import '../../../matchmaking/application/matchmaking_controller.dart';
import '../../../matchmaking/application/practice_config.dart';
import '../../../matchmaking/domain/entities/match.dart';
import '../../../matchmaking/presentation/widgets/host_disconnect_guard.dart';
import '../../../offline/application/offline_room_controller.dart';
import '../../application/basta_boot_controller.dart';
import '../../application/basta_controller.dart';
import '../../application/basta_round_start_gate.dart';
import 'basta_game_screen.dart';
import 'correction_screen.dart';
import 'letter_roulette_screen.dart';
import 'round_result_screen.dart';

/// Contenedor del modo Basta (Stop/Tutti Frutti): observa
/// [bastaControllerProvider] + [activeMatchProvider] y renderiza la vista de
/// cada fase ([BastaPhase]) sobre un único Scaffold brutalista.
///
/// Orquestación del **Parar global (reloj único)**: solo quien complete todas
/// sus categorías puede parar; quien lo hace (o el reloj que expira) escribe
/// `roundPhase='correcting'` en el nodo ([BastaController.stop]) y el resto
/// pasa solo a corrección al verlo en [BastaController.watchMatch]. Aquí solo
/// se alimenta el watcher con cada snapshot del match.
class BastaScreen extends ConsumerStatefulWidget {
  const BastaScreen({super.key, this.practice = false, this.practiceConfig});

  /// `true` en una práctica local (1 jugador, sin red).
  final bool practice;

  /// Configuración de la práctica (tiempo de ronda).
  final PracticeConfig? practiceConfig;

  @override
  ConsumerState<BastaScreen> createState() => _BastaScreenState();
}

class _BastaScreenState extends ConsumerState<BastaScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_boot);
  }

  Future<void> _boot() async {
    final outcome = await ref
        .read(bastaBootControllerProvider)
        .boot(practice: widget.practice, practiceConfig: widget.practiceConfig);

    if (!mounted) return;
    if (outcome == BastaBootOutcome.invalidMatch) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(bastaControllerProvider);
    // ¿Llegó ya el instante compartido de arranque? Lo resuelve el gate contra
    // la hora de servidor, para que todos cambien de pantalla a la vez.
    final roundStartReached = ref.watch(bastaRoundStartGateProvider);
    final lanSession = ref.watch(offlineRoomControllerProvider).matchSession;
    final isLan = lanSession != null && !widget.practice;

    if (isLan) {
      ref.listen(offlineRoomControllerProvider.select((s) => s.bastaState), (prev, next) {
        if (next == null) return;
        ref.read(bastaControllerProvider.notifier).applyLanMessage(next);
      });
      // Si hay resultado LAN, navegar al podio offline
      final lanResult = ref.watch(offlineRoomControllerProvider.select((s) => s.gameResult));
      if (state.finished && lanResult != null) {
        Future.microtask(() { if (context.mounted) context.go('/offline/result', extra: lanResult); });
      }
    }

    // Práctica: sin red, no se observa el nodo (evita rivales fantasma de una
    // partida online anterior, igual que sprint/duel).
    BastaMatch? liveMatch;
    if (!widget.practice && !isLan) {
      final matchValue = ref.watch(activeMatchProvider).value;
      if (matchValue is BastaMatch) liveMatch = matchValue;
      // Alimentar el watcher del controlador (letra del host → `playing`,
      // fin GLOBAL de la ronda → todos a `correcting`) en cada snapshot.
      ref.listen(activeMatchProvider, (prev, next) {
        ref.read(bastaControllerProvider.notifier).watchMatch(next.value);
      });
    }

    // Errores del controlador (p. ej. no se pudo guardar la letra) en SnackBar.
    ref.listen(bastaControllerProvider, (prev, next) {
      final error = next.error;
      if (error != null && error != prev?.error) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(error)));
      }
    });

    return HostDisconnectGuard(
      enabled: !widget.practice && !isLan,
      child: Scaffold(
        body: Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: AppColors.background)),
            const Positioned.fill(child: ScanlineOverlay(opacity: 0.4)),
            SafeArea(
              child: switch (state.phase) {
                BastaPhase.letter => const LetterRouletteScreen(),
                // Letra ya fijada pero aún esperando el instante compartido
                // de arranque (`roundStartAt`): seguir en la ruleta (Paso 5
                // del plan añade ahí la cuenta atrás 3-2-1).
                BastaPhase.playing when !roundStartReached =>
                  const LetterRouletteScreen(),
                BastaPhase.playing => const BastaGameScreen(),
                BastaPhase.correcting => CorrectionScreen(match: liveMatch),
                BastaPhase.results => RoundResultScreen(
                    practiceConfig:
                        widget.practice ? widget.practiceConfig : null,
                  ),
              },
            ),
          ],
        ),
      ),
    );
  }

}