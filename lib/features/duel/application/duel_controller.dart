import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/translation_dictionary.dart';
import '../../matchmaking/application/matchmaking_controller.dart';
import '../../matchmaking/application/room_controller.dart';
import '../../matchmaking/domain/entities/game_mode.dart';
import '../../matchmaking/domain/entities/match.dart';
import '../../matchmaking/domain/entities/player_state.dart';
import '../../matchmaking/domain/entities/translation_round.dart';
import '../../matchmaking/domain/repositories/match_repository.dart';
import '../../offline/application/offline_room_controller.dart';
import '../../offline/domain/entities/lan_match_session.dart';

enum DuelPhase { countdown, playing, finished }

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
    this.direction = TranslationDirection.esToEn,
  });

  final DuelPhase phase;
  final List<TranslationRound> rounds;
  final int roundIndex;
  final int score;
  final int errors;
  final int skips;
  final double wpm;
  final double accuracy;
  final int timeLeft;
  final int duration;
  final int rivalScore;
  final int rivalSkips;
  final bool finished;
  final bool isPractice;

  /// Sentido de la traducción de la partida (config de dominio: la fija el
  /// match online, la sesión LAN o la configuración de práctica).
  final TranslationDirection direction;

  bool get isPlaying => phase == DuelPhase.playing;
  bool get complete => rounds.isNotEmpty && roundIndex >= rounds.length;
  TranslationRound? get currentRound => complete ? null : rounds[roundIndex];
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
    TranslationDirection? direction,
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
        direction: direction ?? this.direction,
      );
}

class DuelController extends StateNotifier<DuelState> {
  DuelController(this._ref) : super(const DuelState());

  final Ref _ref;

  Timer? _ticker;
  int _elapsedSeconds = 0;
  String? _matchId;
  bool _isLan = false;

  bool get isLan => _isLan;

  /// Id de la partida que este controller está jugando (`null` en práctica).
  /// La pantalla de resultado lo usa para no premiar una partida ajena.
  String? get playedMatchId => _matchId;

  void reset() {
    _ticker?.cancel();
    _matchId = null;
    _elapsedSeconds = 0;
    _isLan = false;
    state = const DuelState(phase: DuelPhase.countdown);
  }

  Future<void> start(Match match) async {
    final userId = _ref.read(currentUserProvider).value?.id;
    if (userId == null) return;
    if (match is! DuelMatch) return;
    if (match.isFinished || match.rounds.isEmpty) return;

    _matchId = match.matchId;
    _isLan = false;

    state = state.copyWith(
      phase: DuelPhase.countdown,
      rounds: match.rounds,
      roundIndex: 0,
      score: 0,
      errors: 0,
      skips: 0,
      timeLeft: match.durationSeconds,
      duration: match.durationSeconds,
      direction: match.direction,
    );

    _ticker?.cancel();
    _elapsedSeconds = 0;
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) => _onTick());
  }

  void startPractice(
    List<TranslationRound> rounds,
    int duration, {
    TranslationDirection direction = TranslationDirection.esToEn,
  }) {
    _ticker?.cancel();
    _matchId = null;
    _isLan = false;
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
      direction: direction,
    );

    _ticker = Timer.periodic(const Duration(seconds: 1), (t) => _onTick());
  }

  Future<void> startLan(LanMatchSession session) async {
    _ticker?.cancel();
    _matchId = session.matchId;
    _isLan = true;
    _elapsedSeconds = 0;

    final direction = TranslationDirection.fromKey(session.dictDirection);

    List<TranslationRound> generatedRounds = const [];
    if (session.duelRounds.isNotEmpty) {
      // Rondas ya generadas por el host y difundidas en la sesión: usarlas
      // tal cual para que todos los dispositivos jueguen las mismas palabras.
      generatedRounds = session.duelRounds
          .map((r) => TranslationRound.fromJson(r))
          .toList();
    } else {
      try {
        final dict = _ref.read(translationDictionaryProvider);
        final category = session.category.isEmpty ? null : session.category;
        final questions = await dict.randomQuestions(
          direction,
          category: category,
          count: 20,
        );
        if (questions.isNotEmpty) {
          generatedRounds = questions
              .map((q) => TranslationRound(
                    prompt: q.prompt,
                    answers: q.answers,
                    category: q.category,
                  ))
              .toList();
        }
      } catch (_) {}
    }

    if (generatedRounds.isEmpty) {
      if (session.wordList.isNotEmpty) {
        generatedRounds = session.wordList
            .map((w) => TranslationRound(prompt: w, answers: [w], category: session.category))
            .toList();
      } else {
        generatedRounds = List.generate(
          10,
          (i) => TranslationRound(prompt: 'hola$i', answers: ['hello$i']),
        );
      }
    }

    state = DuelState(
      phase: DuelPhase.countdown,
      rounds: generatedRounds,
      roundIndex: 0,
      score: 0,
      errors: 0,
      skips: 0,
      timeLeft: session.durationSeconds,
      duration: session.durationSeconds,
      isPractice: false,
      direction: direction,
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

  void skip() {
    if (!state.isPlaying || state.finished || state.complete) return;
    state = state.copyWith(
      skips: state.skips + 1,
      roundIndex: state.roundIndex + 1,
    );
    if (state.complete) _finish();
    _reportProgress();
  }

  Future<void> _finish() async {
    _ticker?.cancel();
    final attempts = state.score + state.errors;
    final acc = attempts == 0 ? 1.0 : state.score / attempts;
    final wpm = _elapsedSeconds == 0 ? 0.0 : (state.score / 5.0) / (_elapsedSeconds / 60.0);
    state = state.copyWith(
      phase: DuelPhase.finished,
      finished: true,
      accuracy: acc,
      wpm: wpm,
    );

    if (_isLan && _ref.read(offlineRoomControllerProvider).matchSession != null) {
      final isHost = _ref.read(offlineRoomControllerProvider).isHost;
      final notifier = _ref.read(offlineRoomControllerProvider.notifier);
      final displayName = _ref.read(currentUserProvider).value?.displayName ?? '';
      final snapshot = <String, dynamic>{
        'progress': state.progress,
        'currentIndex': state.roundIndex,
        'wpm': state.wpm,
        'accuracy': state.accuracy,
        'score': state.score,
        'errors': state.errors,
        'skips': state.skips,
        'finished': true,
        'displayName': displayName,
        'finishTimestamp': DateTime.now().millisecondsSinceEpoch,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };
      if (isHost) {
        unawaited(notifier.hostReportFinish(snapshot));
      } else {
        unawaited(notifier.sendFinish(snapshot));
      }
      return;
    }

    final userId = _ref.read(currentUserProvider).value?.id;
    if (_matchId == null || userId == null) return;

    final matchRepo = _ref.read(matchRepositoryProvider);
    await matchRepo.updatePlayerState(
      _matchId!,
      userId: userId,
      snapshot: _currentSnapshot(finished: true, finishNow: true),
    );
    final resolvedWinner = await _tryResolve(userId);
    // Solo cerramos la sala cuando el servidor ya asignó `winnerId`. Si abortó
    // (rival aún no terminó), NO escribimos `status='finished'`: eso haría que
    // la pantalla de resultado se muestre prematuramente con un veredicto
    // parcial. El rival, al terminar, reintentará `resolveWinner` y entonces
    // sí asignará ganador + status='finished' en la misma transacción.
    if (resolvedWinner != null || _allPlayersFinished()) {
      _closeRoom();
    }
  }

  Future<String?> _tryResolve(String userId) async {
    if (_isLan) return null;
    if (_matchId == null) return null;
    return _ref.read(matchRepositoryProvider).resolveWinner(
          _matchId!,
          userId: userId,
          mode: GameMode.duel,
        );
  }

  bool _allPlayersFinished() {
    final match = _ref.read(activeMatchProvider).value;
    if (match == null) return false;
    return match.players.values.every((p) => p.finished);
  }

  void _reportProgress() {
    if (_isLan && _ref.read(offlineRoomControllerProvider).matchSession != null) {
      final wpm = _elapsedSeconds == 0 ? 0.0 : (state.score / 5.0) / (_elapsedSeconds / 60.0);
      final displayName = _ref.read(currentUserProvider).value?.displayName ?? '';
      final snapshot = <String, dynamic>{
        'progress': state.progress,
        'currentIndex': state.roundIndex,
        'wpm': wpm,
        'score': state.score,
        'errors': state.errors,
        'skips': state.skips,
        'finished': state.finished,
        'displayName': displayName,
      };
      final isHost = _ref.read(offlineRoomControllerProvider).isHost;
      final notifier = _ref.read(offlineRoomControllerProvider.notifier);
      if (isHost) {
        unawaited(notifier.hostReportProgress(snapshot));
      } else {
        unawaited(notifier.sendProgress(snapshot));
      }
      return;
    }

    final userId = _ref.read(currentUserProvider).value?.id;
    if (_matchId == null || userId == null) return;
    _ref.read(matchRepositoryProvider).updatePlayerState(
          _matchId!,
          userId: userId,
          snapshot: _currentSnapshot(),
        );
  }

  MatchSnapshot _currentSnapshot({bool finished = false, bool finishNow = false}) {
    final wpm = _elapsedSeconds == 0 ? 0.0 : (state.score / 5.0) / (_elapsedSeconds / 60.0);
    return MatchSnapshot(
      displayName: _ref.read(currentUserProvider).value?.displayName ?? '',
      progress: state.progress,
      currentIndex: state.roundIndex,
      errors: state.errors,
      wpm: wpm,
      finished: finished || state.finished,
      finishTimestamp: finishNow ? DateTime.now().millisecondsSinceEpoch : 0,
      score: state.score,
      skips: state.skips,
    );
  }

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

  void watchLanState(Map<String, Map<String, dynamic>> liveState, String myDeviceId) {
    if (liveState.isEmpty) return;
    int bestScore = -1;
    int bestSkips = 999999;
    bool found = false;
    for (final entry in liveState.entries) {
      if (entry.key == myDeviceId) continue;
      final score = (entry.value['score'] as num?)?.toInt() ?? 0;
      final skips = (entry.value['skips'] as num?)?.toInt() ?? 0;
      if (!found || score > bestScore || (score == bestScore && skips < bestSkips)) {
        bestScore = score;
        bestSkips = skips;
        found = true;
      }
    }
    if (found) {
      state = state.copyWith(rivalScore: bestScore, rivalSkips: bestSkips);
    }
  }

  String? _roomIdToClose() =>
      _ref.read(matchmakingControllerProvider).roomId ?? _ref.read(roomControllerProvider).room?.id;

  void _closeRoom() {
    if (_isLan) return;
    final matchRepo = _ref.read(matchRepositoryProvider);
    if (_matchId == null) return;
    matchRepo.finishMatch(_matchId!, roomId: _roomIdToClose());
  }

  Future<void> quit() async {
    _ticker?.cancel();
    if (_isLan && _ref.read(offlineRoomControllerProvider).matchSession != null) {
      final notifier = _ref.read(offlineRoomControllerProvider.notifier);
      final isHost = _ref.read(offlineRoomControllerProvider).isHost;
      if (!isHost) {
        unawaited(notifier.sendQuit());
      }
      state = state.copyWith(phase: DuelPhase.finished, finished: true);
      return;
    }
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
    final resolvedWinner = await _tryResolve(userId);
    if (resolvedWinner != null || _allPlayersFinished()) {
      _closeRoom();
    }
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
