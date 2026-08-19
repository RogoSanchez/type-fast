import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_background.dart';
import '../../../matchmaking/application/matchmaking_controller.dart';
import '../../../matchmaking/application/practice_config.dart';
import '../../../matchmaking/application/room_controller.dart';
import '../../../matchmaking/domain/entities/game_mode.dart';
import '../../../matchmaking/domain/entities/match.dart';
import '../../application/basta_controller.dart';
import '../../application/basta_defaults.dart';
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
    // Reinicia el estado por si quedó en `results` de una ronda anterior.
    final notifier = ref.read(bastaControllerProvider.notifier);
    notifier.reset();

    if (widget.practice) {
      final cfg =
          widget.practiceConfig ?? PracticeConfig.forMode(GameMode.basta);
      if (!mounted) return;
      notifier.start(
        buildPracticeBastaMatch(
          durationSeconds: cfg.timerSeconds,
          categories: cfg.categories,
        ),
        isHost: true,
      );
      return;
    }

    final match = await ref.read(activeMatchProvider.future).then((m) => m);
    if (!mounted) return;
    if (match is! BastaMatch || match.isFinished) {
      context.go('/');
      return;
    }

    final isHost = ref.read(roomControllerProvider).isHost ||
        ref.read(matchmakingControllerProvider).isHost;
    notifier.start(match, isHost: isHost);
    // Avance inmediato si la letra ya está en el nodo (entrada a ronda en
    // curso): el no-host pasa de `letter` a `playing` sin esperar al stream.
    notifier.watchMatch(match);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(bastaControllerProvider);

    // Práctica: sin red, no se observa el nodo (evita rivales fantasma de una
    // partida online anterior, igual que sprint/duel).
    BastaMatch? liveMatch;
    if (!widget.practice) {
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

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: ColoredBox(color: AppColors.background)),
          const Positioned.fill(child: ScanlineOverlay(opacity: 0.4)),
          SafeArea(
            child: switch (state.phase) {
              BastaPhase.letter => const LetterRouletteScreen(),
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
    );
  }
}