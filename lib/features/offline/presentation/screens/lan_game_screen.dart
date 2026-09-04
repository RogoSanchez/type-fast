import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../basta/presentation/screens/basta_screen.dart';
import '../../../duel/presentation/screens/duel_screen.dart';
import '../../../matchmaking/domain/entities/game_mode.dart';
import '../../../sprint/presentation/screens/sprint_screen.dart';
import '../../application/offline_room_controller.dart';

/// Pantalla LAN: reutiliza las mismas pantallas online (Sprint/Duel/Basta).
///
/// No duplica widgets ni dinámica: delega directamente a
/// [SprintScreen]/[DuelScreen]/[BastaScreen] que ya soportan modo LAN
/// (detectan `offlineRoomControllerProvider.matchSession` en su `_boot`).
class LanGameScreen extends ConsumerWidget {
  const LanGameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offline = ref.watch(offlineRoomControllerProvider);
    final session = offline.matchSession;
    final mode = session == null ? null : GameMode.fromName(session.mode);

    // Basta ya tiene su propio podio final dentro de `BastaScreen`
    // (`RoundResultScreen`, fase `results`): acumula los puntos de todas las
    // rondas y decide su propia salida. Solo sprint/duelo (sin fases
    // intermedias) necesitan el podio LAN dedicado al terminar la partida.
    final needsLanResultScreen = mode != null && mode != GameMode.basta;

    // Si hay resultado autoritativo, ir al podio LAN. `ref.listen` (no
    // `Future.microtask` disparado en cada `build`) para que el efecto se
    // dispare solo cuando `gameResult` realmente cambia.
    if (needsLanResultScreen) {
      ref.listen(
        offlineRoomControllerProvider.select((s) => s.gameResult),
        (prev, next) {
          if (next != null && context.mounted) {
            context.go('/offline/result', extra: next);
          }
        },
      );
    }

    if (session == null ||
        (needsLanResultScreen && offline.gameResult != null)) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Reutiliza la pantalla online correspondiente — sin duplicar UI.
    return switch (mode!) {
      GameMode.duel => const DuelScreen(),
      GameMode.basta => const BastaScreen(),
      GameMode.sprint => const SprintScreen(),
    };
  }
}
