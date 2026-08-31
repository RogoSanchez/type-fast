import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../matchmaking/application/matchmaking_controller.dart';
import '../../matchmaking/application/practice_config.dart';
import '../../matchmaking/application/practice_launcher.dart';
import '../../matchmaking/domain/entities/game_mode.dart';
import '../../matchmaking/domain/entities/match.dart';
import '../../offline/application/offline_room_controller.dart';
import 'duel_controller.dart';

/// Resultado de arrancar una partida de duelo.
enum DuelBootOutcome {
  /// La partida arrancó (práctica, LAN u online).
  started,

  /// El nodo online no sirve (no es un duelo, ya terminó o viene sin rondas):
  /// la pantalla debe volver al menú.
  invalidMatch,
}

/// Arranca una partida de duelo según su transporte.
///
/// Devuelve un [DuelBootOutcome] en vez de navegar: la decisión de dominio
/// ("este match no sirve") queda aquí y la navegación la hace la pantalla.
/// Espejo de `BastaBootController` / `SprintBootController`.
class DuelBootController {
  DuelBootController(this._ref);

  final Ref _ref;

  Future<DuelBootOutcome> boot({
    required bool practice,
    PracticeConfig? practiceConfig,
  }) async {
    final notifier = _ref.read(duelControllerProvider.notifier);
    // Reinicia por si quedó en `finished` de la partida anterior.
    notifier.reset();

    if (practice) {
      final cfg = practiceConfig ?? PracticeConfig.forMode(GameMode.duel);
      final rounds = await buildDuelRounds(
        _ref.read(translationDictionaryProvider),
        cfg,
      );
      notifier.startPractice(
        rounds,
        cfg.timerSeconds,
        direction: cfg.direction,
      );
      return DuelBootOutcome.started;
    }

    // LAN offline.
    final lanSession = _ref.read(offlineRoomControllerProvider).matchSession;
    if (lanSession != null) {
      await notifier.startLan(lanSession);
      return DuelBootOutcome.started;
    }

    // El modo duelo viaja como su variante sellada (DuelMatch): sin rondas de
    // traducción no hay duelo que jugar. Cualquier otro modo -> inicio.
    final match = await _ref.read(activeMatchProvider.future);
    if (match is! DuelMatch || match.isFinished || match.rounds.isEmpty) {
      return DuelBootOutcome.invalidMatch;
    }
    notifier.start(match);
    return DuelBootOutcome.started;
  }
}

final duelBootControllerProvider = Provider<DuelBootController>(
  (ref) => DuelBootController(ref),
);
