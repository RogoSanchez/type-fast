import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../matchmaking/application/matchmaking_controller.dart';
import '../../matchmaking/application/room_controller.dart';
import '../../matchmaking/domain/entities/game_mode.dart';
import '../../matchmaking/domain/entities/match.dart';
import '../../matchmaking/domain/entities/player_state.dart';
import '../../matchmaking/domain/entities/translation_round.dart';
import '../../matchmaking/domain/repositories/match_repository.dart';

enum DuelPhase { countdown, playing, finished }

/// Estado del modo Duelo de Traducción.
///
/// Cada ronda muestra una palabra en un idioma ([rounds][TranslationRound.prompt])
/// y el jugador debe teclear su traducción al idioma contrario. Se aceptan
/// todas las respuestas válidas de la ronda ([TranslationRound.accepts]), así
/// que un diccionario puede ofrecer varias traducciones por palabra.
/// Gana quien más rondas acertadas tenga ([score]) al acabar el temporizador;
/// desempates: menos cambios de palabra ([skips]) y mayor WPM.
class DuelState {
  const DuelState({
    this.phase = DuelPhase.countdown,
    this.rounds = const <TranslationRound>[],
    this.roundIndex = 0,
    this.score = 0,
    this.errors = 0,
    this.skips = 0,
    this.wpm = 0,
    this.accuracy = 1,
    this.timeLeft = 0,
    this.duration = 20,
    this.rivalScore = 0,
    this.rivalSkips = 0,
    this.finished = false,
    this.isPractice = false,
  });

  final DuelPhase phase;
  final List<TranslationRound> rounds;
  final int roundIndex; // ronda actual (0-based)
  final int score; // rondas acertadas
  final int errors; // intentos fallidos
  final int skips; // palabras cambiadas ('no la sé')
  final double wpm;
  final double accuracy; // 0.0 - 1.0
  final int timeLeft;
  final int duration;
  final int rivalScore;
  final int rivalSkips;
  final bool finished;

  /// `true` cuando la partida es una práctica local (1 jugador, sin red).
  final bool isPractice;

  bool get isPlaying => phase == DuelPhase.playing;

  /// `true` cuando ya se respondieron todas las rondas.
  bool get complete => rounds.isNotEmpty && roundIndex >= rounds.length;

  /// Ronda en curso (o `null` si no hay rondas o ya se completaron).
  TranslationRound? get currentRound => complete ? null : rounds[roundIndex];

  /// Progreso de rondas respondidas (0.0 - 1.0).
  double get progress => rounds.isEmpty ? 0 : roundIndex / rounds.length;

  DuelState copyWith({
    DuelPhase? phase,
    List<TranslationRound>? rounds,
    int? roundIndex,
    int? score,
    int? errors,
    int? skips,
    double? wpm,
    double? accuracy,
    int? timeLeft,
    int? duration,
    int? rivalScore,
    int? rivalSkips,
    bool? finished,
    bool? isPractice,
  }) =>
      DuelState(
        phase: phase ?? this.phase,
        rounds: rounds ?? this.rounds,
        roundIndex: roundIndex ?? this.roundIndex,
        score: score ?? this.score,
        errors: errors ?? this.errors,
        skips: skips ?? this.skips,
        wpm: wpm ?? this.wpm,
        accuracy: accuracy ?? this.accuracy,
        timeLeft: timeLeft ?? this.timeLeft,
        duration: duration ?? this.duration,
        rivalScore: rivalScore ?? this.rivalScore,
        rivalSkips: rivalSkips ?? this.rivalSkips,
        finished: finished ?? this.finished,
        isPractice: isPractice ?? this.isPractice,
      );
}

class DuelController extends StateNotifier<DuelState> {
  DuelController(this._ref) : super(const DuelState());

  final Ref _ref;

  Timer? _ticker;
  int _elapsedSeconds = 0;
  String? _matchId;
  bool _resolved = false;

  /// Reinicia el controlador a un estado de partida nueva (countdown).
  void reset() {
    _ticker?.cancel();
    _matchId = null;
    _resolved = false;
    _elapsedSeconds = 0;
    state = const DuelState(phase: DuelPhase.countdown);
  }

  /// Arranca la partida con las rondas del nodo `activeMatches`.
  Future<void> start(Match match) async {
    final userId = _ref.read(currentUserProvider).value?.id;
    if (userId == null) return;
    if (match.isFinished || match.rounds.isEmpty) return;

    _matchId = match.matchId;
    _resolved = false;

    state = state.copyWith(
      phase: DuelPhase.countdown,
      rounds: match.rounds,
      roundIndex: 0,
      score: 0,
      errors: 0,
      skips: 0,
      timeLeft: match.durationSeconds,
      duration: match.durationSeconds,
    );

    // Countdown de 3s para que ambos jugadores empiecen juntos.
    _ticker?.cancel();
    _elapsedSeconds = 0;
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) => _onTick());
  }

  /// Arranca una sesión de práctica local (1 jugador, sin Firebase).
  ///
  /// Replica el arranque de [start] con las [rounds] recibidas, pero fuerza
  /// `_matchId = null`: así `_reportProgress`, `_finish`, `_tryResolve` y
  /// `_closeRoom` quedan inactivos (todos guardan con `_matchId == null`) y la
  /// práctica nunca escribe en red, aunque el jugador venga de una partida
  /// online con `_matchId` stale.
  void startPractice(List<TranslationRound> rounds, int duration) {
    _ticker?.cancel();
    _matchId = null; // garantía anti-fuga: nunca escribir a una partida previa.
    _resolved = false;
    _elapsedSeconds = 0;

    state = DuelState(
      phase: DuelPhase.countdown,
      rounds: rounds,
      roundIndex: 0,
      score: 0,
      errors: 0,
      skips: 0,
      timeLeft: duration,
      duration: duration,
      isPractice: true,
    );

    _ticker = Timer.periodic(const Duration(seconds: 1), (t) => _onTick());
  }

  void _onTick() {
    _elapsedSeconds++;
    if (state.phase == DuelPhase.countdown) {
      final remaining = 3 - _elapsedSeconds;
      if (remaining <= 0) {
        state = state.copyWith(
          phase: DuelPhase.playing,
          timeLeft: state.duration,
        );
      } else {
        state = state.copyWith(timeLeft: remaining);
      }
      return;
    }

    if (state.phase == DuelPhase.playing) {
      final timeLeft = state.timeLeft - 1;
      state = state.copyWith(timeLeft: timeLeft);
      _reportProgress();
      if (timeLeft <= 0) _finish();
    }
  }

  /// Envía una traducción para la ronda actual: la acierta si coincide con
  /// cualquiera de las respuestas válidas de la ronda. Un fallo cuenta como
  /// error y NO avanza de ronda (hay que acertar o saltar la palabra).
  void submit(String input) {
    if (!state.isPlaying || state.finished || state.complete) return;

    final round = state.currentRound;
    if (round == null) return;

    if (round.accepts(input)) {
      state = state.copyWith(
        score: state.score + 1,
        roundIndex: state.roundIndex + 1,
      );
      if (state.complete) _finish();
    } else {
      state = state.copyWith(errors: state.errors + 1);
    }
    _reportProgress();
  }

  /// Cambia la palabra actual sin acertarla: cuenta un "cambio" que actúa
  /// como desempate del modo duelo (menos cambios gana).
  void skip() {
    if (!state.isPlaying || state.finished || state.complete) return;
    state = state.copyWith(
      skips: state.skips + 1,
      roundIndex: state.roundIndex + 1,
    );
    if (state.complete) _finish();
    _reportProgress();
  }

  void _finish() {
    _ticker?.cancel();
    final attempts = state.score + state.errors;
    final acc = attempts == 0
        ? 1.0
        : state.score / attempts;
    final wpm = _elapsedSeconds == 0
        ? 0.0
        : (state.score / 5.0) / (_elapsedSeconds / 60.0);
    state = state.copyWith(
      phase: DuelPhase.finished,
      finished: true,
      accuracy: acc,
      wpm: wpm,
    );

    final userId = _ref.read(currentUserProvider).value?.id;
    if (_matchId == null || userId == null) return;

    final matchRepo = _ref.read(matchRepositoryProvider);
    matchRepo.updatePlayerState(
      _matchId!,
      userId: userId,
      snapshot: _currentSnapshot(finished: true, finishNow: true),
    );
    _tryResolve(userId);
    _closeRoom();
  }

  /// Reporta el progreso en vivo del jugador (cada segundo).
  void _reportProgress() {
    final userId = _ref.read(currentUserProvider).value?.id;
    if (_matchId == null || userId == null) return;
    _ref.read(matchRepositoryProvider).updatePlayerState(
          _matchId!,
          userId: userId,
          snapshot: _currentSnapshot(),
        );
  }

  MatchSnapshot _currentSnapshot({bool finished = false, bool finishNow = false}) {
    final wpm = _elapsedSeconds == 0
        ? 0.0
        : (state.score / 5.0) / (_elapsedSeconds / 60.0);
    return MatchSnapshot(
      displayName: _ref.read(currentUserProvider).value?.displayName ?? '',
      progress: state.progress,
      currentIndex: state.roundIndex,
      errors: state.errors,
      wpm: wpm,
      finished: finished || state.finished,
      finishTimestamp: finishNow
          ? DateTime.now().millisecondsSinceEpoch
          : 0,
      score: state.score,
      skips: state.skips,
    );
  }

  /// Observa el nodo de la partida para ver el avance del rival.
  void watchRival(Match? match) {
    if (match == null) return;
    final userId = _ref.read(currentUserProvider).value?.id;
    if (userId == null) return;

    PlayerState? rival;
    for (final e in match.players.entries) {
      if (e.key != userId) {
        if (rival == null || e.value.score > rival.score) {
          rival = e.value;
        }
      }
    }
    if (rival == null) return;

    state = state.copyWith(
      rivalScore: rival.score,
      rivalSkips: rival.skips,
    );
  }

  /// Resuelve el ganador del duelo de forma autoritativa (transacción).
  Future<void> _tryResolve(String userId) async {
    if (_resolved || _matchId == null) return;
    _resolved = true;
    await _ref.read(matchRepositoryProvider).resolveWinner(
          _matchId!,
          userId: userId,
          mode: GameMode.duel,
        );
  }

  /// Id de la sala a cerrar al terminar la partida (mismo acoplamiento que el
  /// modo Sprint: flujo legacy de matchmaking o sala persistente del lobby).
  String? _roomIdToClose() =>
      _ref.read(matchmakingControllerProvider).roomId ??
      _ref.read(roomControllerProvider).room?.id;

  void _closeRoom() {
    final matchRepo = _ref.read(matchRepositoryProvider);
    if (_matchId == null) return;
    matchRepo.finishMatch(_matchId!, roomId: _roomIdToClose());
  }

  /// Abandona la partida: reporta el estado actual como final y resuelve
  /// el ganador (el rival gana si nosotros no acertamos más rondas).
  void quit() {
    _ticker?.cancel();
    final userId = _ref.read(currentUserProvider).value?.id;
    if (_matchId == null || userId == null) {
      state = state.copyWith(phase: DuelPhase.finished, finished: true);
      return;
    }
    state = state.copyWith(phase: DuelPhase.finished, finished: true);
    _ref.read(matchRepositoryProvider).updatePlayerState(
          _matchId!,
          userId: userId,
          snapshot: _currentSnapshot(finished: true, finishNow: true),
        );
    _tryResolve(userId);
    _closeRoom();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}

final duelControllerProvider = StateNotifierProvider<DuelController, DuelState>(
  (ref) => DuelController(ref),
);
