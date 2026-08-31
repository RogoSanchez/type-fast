import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../matchmaking/application/matchmaking_controller.dart';
import '../../matchmaking/application/practice_config.dart';
import '../../matchmaking/application/room_controller.dart';
import '../../matchmaking/domain/entities/game_mode.dart';
import '../../matchmaking/domain/entities/match.dart';
import '../../offline/application/offline_room_controller.dart';
import 'basta_controller.dart';
import 'basta_defaults.dart';

/// Resultado de arrancar una partida de basta.
enum BastaBootOutcome {
  /// La partida arrancó (práctica, LAN u online).
  started,

  /// El nodo online no sirve (no es una partida de basta, o ya terminó):
  /// la pantalla debe volver al menú.
  invalidMatch,
}

/// Arranca una partida de basta según su transporte.
///
/// Devuelve un [BastaBootOutcome] en vez de navegar: la decisión de dominio
/// ("este match no sirve") queda aquí y la navegación la hace la pantalla.
class BastaBootController {
  BastaBootController(this._ref);

  final Ref _ref;

  Future<BastaBootOutcome> boot({
    required bool practice,
    PracticeConfig? practiceConfig,
  }) async {
    final notifier = _ref.read(bastaControllerProvider.notifier);
    // Reinicia por si quedó en `results` de una ronda anterior.
    notifier.reset();

    if (practice) {
      final cfg = practiceConfig ?? PracticeConfig.forMode(GameMode.basta);
      notifier.start(
        buildPracticeBastaMatch(
          durationSeconds: cfg.timerSeconds,
          categories: cfg.categories,
        ),
        isHost: true,
      );
      return BastaBootOutcome.started;
    }

    final offline = _ref.read(offlineRoomControllerProvider);
    final lanSession = offline.matchSession;
    if (lanSession != null) {
      await notifier.startLan(lanSession, isHost: offline.isHost);
      return BastaBootOutcome.started;
    }

    final match = await _ref.read(activeMatchProvider.future);
    if (match is! BastaMatch || match.isFinished) {
      return BastaBootOutcome.invalidMatch;
    }

    final isHost = _ref.read(roomControllerProvider).isHost ||
        _ref.read(matchmakingControllerProvider).isHost;
    notifier.start(match, isHost: isHost);
    // Avance inmediato si la letra ya está en el nodo (entrada a una ronda en
    // curso): el no-host pasa de `letter` a `playing` sin esperar al stream.
    notifier.watchMatch(match);
    return BastaBootOutcome.started;
  }
}

final bastaBootControllerProvider = Provider<BastaBootController>(
  (ref) => BastaBootController(ref),
);
