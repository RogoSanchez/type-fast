import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/ranking.dart';
import '../../duel/application/duel_controller.dart';
import '../../history/application/history_controller.dart';
import '../../history/domain/entities/match_record.dart';
import '../../matchmaking/application/matchmaking_controller.dart';
import '../../matchmaking/domain/entities/game_mode.dart';
import '../../matchmaking/domain/entities/match.dart';
import '../../matchmaking/domain/entities/match_outcome.dart';
import '../../matchmaking/domain/entities/player_state.dart';
import 'sprint_controller.dart';

/// Vista de la pantalla de resultado de una partida online (Sprint o Duelo),
/// ya calculada: podio ordenado, resultado del jugador local y sus métricas.
///
/// Antes todo esto se recalculaba dentro del `build()` de la pantalla.
@immutable
class MatchResultView {
  const MatchResultView({
    required this.ranked,
    required this.outcome,
    required this.winnerIds,
    required this.winnerName,
    required this.myUid,
    required this.myScore,
    required this.myWpm,
    required this.myAccuracy,
    required this.isDuel,
  });

  /// Todos los jugadores ordenados por posición (el primero es el ganador).
  final List<MapEntry<String, PlayerState>> ranked;

  final MatchOutcome outcome;

  /// Ids del primer puesto: uno si hay ganador único, varios en empate.
  final Set<String> winnerIds;

  final String? winnerName;

  /// Uid del jugador local, para resaltar su fila en el podio.
  final String myUid;
  final int myScore;
  final double myWpm;
  final double myAccuracy;
  final bool isDuel;

  static Comparator<MapEntry<String, PlayerState>> _comparator({
    required bool isDuel,
  }) =>
      (a, b) {
        final aScore = a.value.score;
        final bScore = b.value.score;
        if (aScore != bScore) return bScore.compareTo(aScore);
        if (isDuel) {
          final aSkips = a.value.skips;
          final bSkips = b.value.skips;
          if (aSkips != bSkips) return aSkips.compareTo(bSkips);
        }
        return b.value.wpm.compareTo(a.value.wpm);
      };

  /// Ordena a TODOS los jugadores: mayor `score` primero; en duelo el empate
  /// se rompe por menos `skips` y luego por mayor WPM; en sprint por WPM.
  static List<MapEntry<String, PlayerState>> rankPlayers(
    Match match, {
    required bool isDuel,
  }) =>
      rankWithTiebreak(
        match.players.entries.toList(),
        _comparator(isDuel: isDuel),
      ).ranked;

  /// Ids del primer puesto: el `winnerId` autoritativo del servidor si ya
  /// hay uno asignado; si no (partida sin resolver aún, o empate ya resuelto
  /// por el servidor con `winnerId == null`), todos los que comparten el
  /// primer puesto del podio local.
  static Set<String> winnerIdsFor(Match match, {required bool isDuel}) {
    if (match.status == 'finished' && match.winnerId != null) {
      return {match.winnerId!};
    }
    final comparator = _comparator(isDuel: isDuel);
    final rank = rankWithTiebreak(match.players.entries.toList(), comparator);
    if (rank.ranked.isEmpty) return const {};
    if (!rank.isDraw) return {rank.ranked.first.key};
    return rank.ranked
        .takeWhile((e) => comparator(rank.ranked.first, e) == 0)
        .map((e) => e.key)
        .toSet();
  }

  /// Resultado personal: `draw` si el servidor resolvió un empate o si el
  /// primer puesto del podio local queda empatado; si no, `win`/`loss` según
  /// si [userId] está en el primer puesto.
  static MatchOutcome outcomeFor(
    Match match,
    String userId, {
    required bool isDuel,
  }) {
    if (match.status == 'finished' && match.winnerId == null) {
      return MatchOutcome.draw;
    }
    final winnerIds = winnerIdsFor(match, isDuel: isDuel);
    if (winnerIds.length > 1) return MatchOutcome.draw;
    return winnerIds.contains(userId) ? MatchOutcome.win : MatchOutcome.loss;
  }
}

/// Resultado de la partida activa, derivado del match y del controller del
/// modo correspondiente.
///
/// Se construye **encima** de `sprintControllerProvider`/`duelControllerProvider`
/// para que los overrides de los tests sigan aplicando.
final matchResultViewProvider = Provider<MatchResultView?>((ref) {
  final match = ref.watch(activeMatchProvider).value;
  final user = ref.watch(currentUserProvider).value;

  final isDuel = (match?.mode ?? GameMode.sprint) == GameMode.duel;

  // El estado del modo activo trae las métricas del jugador local.
  final int myScore;
  final double myWpm;
  final double myAccuracy;
  if (isDuel) {
    final game = ref.watch(duelControllerProvider);
    myScore = game.score;
    myWpm = game.wpm;
    myAccuracy = game.accuracy;
  } else {
    final game = ref.watch(sprintControllerProvider);
    myScore = game.currentWordIndex;
    myWpm = game.wpm;
    myAccuracy = game.accuracy;
  }

  if (match == null || user == null) {
    return MatchResultView(
      ranked: const [],
      outcome: MatchOutcome.loss,
      winnerIds: const {},
      winnerName: null,
      myUid: user?.id ?? '',
      myScore: myScore,
      myWpm: myWpm,
      myAccuracy: myAccuracy,
      isDuel: isDuel,
    );
  }

  final ranked = MatchResultView.rankPlayers(match, isDuel: isDuel);
  return MatchResultView(
    ranked: ranked,
    outcome: MatchResultView.outcomeFor(match, user.id, isDuel: isDuel),
    winnerIds: MatchResultView.winnerIdsFor(match, isDuel: isDuel),
    winnerName: ranked.isEmpty ? null : ranked.first.value.displayName,
    myUid: user.id,
    myScore: myScore,
    myWpm: myWpm,
    myAccuracy: myAccuracy,
    isDuel: isDuel,
  );
});

/// Efectos posteriores a una partida: guardar en el historial y premiar al
/// ganador. Garantiza que ocurran **una sola vez** por partida, incluso si la
/// pantalla se reconstruye o se vuelve a entrar por ruta.
class MatchResultController {
  MatchResultController(this._ref);

  final Ref _ref;

  /// `matchId` ya procesado, para no escribir dos veces el mismo resultado.
  String? _savedMatchId;

  /// Id de la partida que el jugador local acaba de jugar, según el controller
  /// del modo. `null` en práctica (que no pasa por esta pantalla).
  String? _playedMatchId(bool isDuel) => isDuel
      ? _ref.read(duelControllerProvider.notifier).playedMatchId
      : _ref.read(sprintControllerProvider.notifier).playedMatchId;

  Future<void> saveResult() async {
    final match = _ref.read(activeMatchProvider).value;
    final user = _ref.read(currentUserProvider).value;
    if (match == null || user == null) return;
    if (_savedMatchId == match.matchId) return;

    // Solo se guarda y se premia la partida que este jugador REALMENTE jugó.
    // Sin esta guarda, entrar al resultado con otra partida activa (p. ej. una
    // recién creada) escribía un registro de historial falso y regalaba las
    // monedas de victoria por una partida que nadie llegó a jugar.
    final isDuel = match.mode == GameMode.duel;
    if (_playedMatchId(isDuel) != match.matchId) return;

    _savedMatchId = match.matchId;

    final view = _ref.read(matchResultViewProvider);
    if (view == null) return;

    await _ref.read(historyRepositoryProvider).add(
          MatchRecord(
            matchId: match.matchId,
            mode: match.mode,
            outcome: view.outcome,
            score: view.myScore,
            wpm: view.myWpm,
            accuracy: view.myAccuracy,
            playedAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );

    // El historial se cachea en `historyControllerProvider`: sin este
    // invalidate, Historial y Estadísticas no se enteran de la partida
    // recién guardada hasta el próximo reinicio.
    _ref.invalidate(historyControllerProvider);

    // Con empate cobran todos los jugadores del primer puesto.
    await _ref.read(coinsControllerProvider).awardWinIfInWinnerSet(
          winnerIds: view.winnerIds,
          localId: user.id,
        );
  }
}

final matchResultControllerProvider = Provider<MatchResultController>(
  (ref) => MatchResultController(ref),
);
