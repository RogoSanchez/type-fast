import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../matchmaking/application/matchmaking_controller.dart';
import '../../matchmaking/application/practice_config.dart';
import '../../matchmaking/application/practice_launcher.dart';
import '../../matchmaking/domain/entities/game_mode.dart';
import '../../matchmaking/domain/entities/match.dart';
import '../../offline/application/offline_room_controller.dart';
import 'sprint_controller.dart';

/// Resultado de arrancar una partida de contrarreloj.
enum SprintBootOutcome {
  /// La partida arrancó (práctica, LAN u online).
  started,

  /// El nodo online no sirve (no es una partida de sprint, o ya terminó):
  /// la pantalla debe volver al menú.
  invalidMatch,
}

/// Arranca una partida de contrarreloj según su transporte.
///
/// Devuelve un [SprintBootOutcome] en vez de navegar: la decisión de dominio
/// ("este match no sirve") queda aquí y la navegación la hace la pantalla.
/// Espejo de `BastaBootController`.
class SprintBootController {
  SprintBootController(this._ref);

  final Ref _ref;

  Future<SprintBootOutcome> boot({
    required bool practice,
    PracticeConfig? practiceConfig,
  }) async {
    final notifier = _ref.read(sprintControllerProvider.notifier);
    // Reinicia por si quedó en `finished` de la partida anterior; de lo
    // contrario el primer build redirigiría al resultado.
    notifier.reset();

    if (practice) {
      final cfg = practiceConfig ?? PracticeConfig.forMode(GameMode.sprint);
      final words = await buildSprintWords(_ref.read(wordBankProvider), cfg);
      notifier.startPractice(words, cfg.timerSeconds);
      return SprintBootOutcome.started;
    }

    // LAN offline: reutiliza SprintScreen con LanMatchSession.
    final lanSession = _ref.read(offlineRoomControllerProvider).matchSession;
    if (lanSession != null) {
      await notifier.startLan(lanSession);
      return SprintBootOutcome.started;
    }

    final match = await _ref.read(activeMatchProvider.future);
    if (match is! SprintMatch || match.isFinished) {
      return SprintBootOutcome.invalidMatch;
    }
    notifier.start(match);
    return SprintBootOutcome.started;
  }
}

final sprintBootControllerProvider = Provider<SprintBootController>(
  (ref) => SprintBootController(ref),
);
