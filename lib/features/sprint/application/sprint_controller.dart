import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../matchmaking/application/matchmaking_controller.dart';
import '../../matchmaking/application/room_controller.dart';
import '../../matchmaking/domain/entities/game_mode.dart';
import '../../matchmaking/domain/entities/match.dart';
import '../../matchmaking/domain/entities/player_state.dart';
import '../../matchmaking/domain/repositories/match_repository.dart';
import '../../offline/application/offline_room_controller.dart';
import '../../offline/domain/entities/lan_match_session.dart';

enum SprintPhase { countdown, playing, finished }

class FallingWord {
  FallingWord({
    required this.text,
    required this.x,
    required this.speed,
  });

  final String text;
  final double x;
  final double speed;
  double y = 0;
  int typed = 0;
  bool active = false;

  bool get complete => typed >= text.length;
}

class SprintState {
  const SprintState({
    this.phase = SprintPhase.countdown,
    this.words = const [],
    this.inputBuffer = '',
    this.currentWordIndex = 0,
    this.totalChars = 0,
    this.errors = 0,
    this.wpm = 0,
    this.accuracy = 1,
    this.timeLeft = 0,
    this.duration = 60,
    this.rivalProgress = 0,
    this.finished = false,
    this.isPractice = false,
  });

  final SprintPhase phase;
  final List<FallingWord> words;
  final String inputBuffer;
  final int currentWordIndex;
  final int totalChars;
  final int errors;
  final double wpm;
  final double accuracy;
  final int timeLeft;
  final int duration;
  final double rivalProgress;
  final bool finished;
  final bool isPractice;

  bool get isPlaying => phase == SprintPhase.playing;

  double get progress => min(1.0, currentWordIndex / 25);

  SprintState copyWith({
    SprintPhase? phase,
    List<FallingWord>? words,
    String? inputBuffer,
    int? currentWordIndex,
    int? totalChars,
    int? errors,
    double? wpm,
    double? accuracy,
    int? timeLeft,
    int? duration,
    double? rivalProgress,
    bool? finished,
    bool? isPractice,
  }) =>
      SprintState(
        phase: phase ?? this.phase,
        words: words ?? this.words,
        inputBuffer: inputBuffer ?? this.inputBuffer,
        currentWordIndex: currentWordIndex ?? this.currentWordIndex,
        totalChars: totalChars ?? this.totalChars,
        errors: errors ?? this.errors,
        wpm: wpm ?? this.wpm,
        accuracy: accuracy ?? this.accuracy,
        timeLeft: timeLeft ?? this.timeLeft,
        duration: duration ?? this.duration,
        rivalProgress: rivalProgress ?? this.rivalProgress,
        finished: finished ?? this.finished,
        isPractice: isPractice ?? this.isPractice,
      );
}

class SprintController extends StateNotifier<SprintState> {
  SprintController(this._ref) : super(const SprintState());

  final Ref _ref;
  final Random _rand = Random();

  Timer? _ticker;
  Timer? _frameTimer;
  int _elapsedSeconds = 0;
  String? _matchId;
  bool _isLan = false;

  List<String> _pool = [];
  int _spawnIndex = 0;
  double _elapsedFrames = 0;
  double _nextSpawnAt = 0.8;

  /// Último texto visto en el campo de captura, para reconstruir por
  /// diferencia qué tecleó el jugador (ver [onRawInput]).
  String _rawText = '';

  bool get isLan => _isLan;

  /// Id de la partida que este controller está jugando (`null` en práctica).
  /// La pantalla de resultado lo usa para no premiar una partida ajena.
  String? get playedMatchId => _matchId;

  void reset() {
    _ticker?.cancel();
    _frameTimer?.cancel();
    _matchId = null;
    _isLan = false;
    _pool = [];
    _spawnIndex = 0;
    _elapsedSeconds = 0;
    _elapsedFrames = 0;
    _rawText = '';
    state = const SprintState(phase: SprintPhase.countdown);
  }

  Future<void> start(Match match) async {
    final userId = _ref.read(currentUserProvider).value?.id;
    if (userId == null) return;
    if (match is! SprintMatch) return;
    if (match.isFinished) return;

    _matchId = match.matchId;
    _isLan = false;
    _rawText = '';
    _pool = List.of(match.wordList);
    if (_pool.isEmpty) _pool = const ['hola', 'mundo', 'tecla', 'veloz'];

    state = state.copyWith(
      phase: SprintPhase.countdown,
      words: const [],
      inputBuffer: '',
      currentWordIndex: 0,
      totalChars: 0,
      errors: 0,
      timeLeft: match.durationSeconds,
      duration: match.durationSeconds,
    );

    _ticker?.cancel();
    _elapsedSeconds = 0;
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) => _onTick());
  }

  void startPractice(List<String> words, int duration) {
    _ticker?.cancel();
    _frameTimer?.cancel();
    _matchId = null;
    _isLan = false;
    _pool = List.of(words);
    if (_pool.isEmpty) _pool = const ['hola', 'mundo', 'tecla', 'veloz'];
    _spawnIndex = 0;
    _elapsedSeconds = 0;
    _elapsedFrames = 0;
    _rawText = '';

    state = SprintState(
      phase: SprintPhase.countdown,
      isPractice: true,
      timeLeft: duration,
      duration: duration,
    );

    _ticker = Timer.periodic(const Duration(seconds: 1), (t) => _onTick());
  }

  Future<void> startLan(LanMatchSession session, [Ref? refOverride]) async {
    _ticker?.cancel();
    _frameTimer?.cancel();
    _matchId = session.matchId;
    _isLan = true;
    _pool = List.of(session.wordList);
    if (_pool.isEmpty) _pool = const ['hola', 'mundo', 'tecla', 'veloz'];
    _spawnIndex = 0;
    _elapsedSeconds = 0;
    _elapsedFrames = 0;
    _rawText = '';

    state = SprintState(
      phase: SprintPhase.countdown,
      isPractice: false,
      timeLeft: session.durationSeconds,
      duration: session.durationSeconds,
    );

    _ticker = Timer.periodic(const Duration(seconds: 1), (t) => _onTick());
  }

  void _onTick() {
    _elapsedSeconds++;
    if (state.phase == SprintPhase.countdown) {
      final remaining = 3 - _elapsedSeconds;
      if (remaining <= 0) {
        state = state.copyWith(
          phase: SprintPhase.playing,
          timeLeft: state.duration,
        );
        _startSpawning();
      } else {
        state = state.copyWith(timeLeft: remaining);
      }
      return;
    }

    if (state.phase == SprintPhase.playing) {
      final timeLeft = state.timeLeft - 1;
      state = state.copyWith(timeLeft: timeLeft);
      _reportProgress();
      if (timeLeft <= 0) _finish();
    }
  }

  void _startSpawning() {
    _frameTimer?.cancel();
    _elapsedFrames = 0;
    _nextSpawnAt = 0.8;
    _frameTimer = Timer.periodic(const Duration(milliseconds: 33), (t) {
      _stepFrames(0.033);
    });
  }

  void _stepFrames(double dt) {
    if (state.phase != SprintPhase.playing) return;
    _elapsedFrames += dt;

    final words = [...state.words];

    for (final w in words) {
      w.y += w.speed * dt;
    }
    words.removeWhere((w) => w.y >= 1.0 || w.complete);

    if (_elapsedFrames >= _nextSpawnAt) {
      final word = _nextWord();
      if (word != null) words.add(word);
      _nextSpawnAt += 1.4;
    }

    if (!words.any((w) => w.active)) {
      state = state.copyWith(words: words, inputBuffer: '');
    } else {
      state = state.copyWith(words: words);
    }
  }

  FallingWord? _nextWord() {
    if (_pool.isEmpty) return null;
    final text = _pool[_spawnIndex % _pool.length];
    _spawnIndex++;
    final safeX = 0.05 + _rand.nextDouble() * (0.90 - 0.045 * text.length);
    return FallingWord(
      text: text,
      x: safeX.clamp(0.05, 0.75),
      speed: 0.12 + _rand.nextDouble() * 0.18,
    );
  }

  /// Procesa el texto **completo** del campo de captura y sintetiza a partir
  /// de él las pulsaciones ([typeCharacter] / [deleteChar]).
  ///
  /// Compara contra el texto anterior por prefijo común en vez de asumir que
  /// solo cambió el último carácter: así funciona igual con teclas sueltas,
  /// borrados múltiples, pegado y con las reescrituras del IME (que sustituyen
  /// el texto entero de golpe).
  ///
  /// Devuelve `true` cuando el campo debe vaciarse — el buffer quedó vacío
  /// porque la palabra se completó o se reinició tras un error—; es la única
  /// responsabilidad que le queda al widget.
  bool onRawInput(String text) {
    var common = 0;
    while (common < text.length &&
        common < _rawText.length &&
        text[common] == _rawText[common]) {
      common++;
    }

    for (var i = _rawText.length; i > common; i--) {
      deleteChar();
    }
    for (final ch in text.substring(common).split('')) {
      typeCharacter(ch);
    }

    if (state.inputBuffer.isEmpty && text.isNotEmpty) {
      _rawText = '';
      return true;
    }
    _rawText = text;
    return false;
  }

  void typeCharacter(String ch) {
    if (!state.isPlaying || state.finished) return;
    if (ch == ' ') return;

    final buffer = (state.inputBuffer + ch).toLowerCase();
    final words = [...state.words];

    final matches = words.where((w) => w.text.startsWith(buffer)).toList();
    if (matches.isEmpty) {
      _registerError(words, buffer);
      return;
    }

    for (final w in words) {
      w.active = false;
    }
    var best = matches.first;
    for (final w in matches) {
      if (w.y > best.y) best = w;
    }
    best.active = true;
    best.typed = buffer.length;

    if (best.complete) {
      words.remove(best);
      state = state.copyWith(
        words: words,
        inputBuffer: '',
        currentWordIndex: state.currentWordIndex + 1,
        totalChars: state.totalChars + 1,
      );
    } else {
      state = state.copyWith(
        words: words,
        inputBuffer: buffer,
        totalChars: state.totalChars + 1,
      );
    }
  }

  void _registerError(List<FallingWord> words, String buffer) {
    var bestLen = 0;
    for (final w in state.words) {
      var i = 0;
      while (i < buffer.length && i < w.text.length && buffer[i] == w.text[i]) {
        i++;
      }
      if (i > bestLen) bestLen = i;
    }
    final newBuffer = bestLen == 0 ? '' : buffer.substring(0, bestLen);

    for (final w in words) {
      w.active = false;
    }
    if (newBuffer.isNotEmpty) {
      final matches = words.where((w) => w.text.startsWith(newBuffer)).toList();
      if (matches.isNotEmpty) {
        var best = matches.first;
        for (final w in matches) {
          if (w.y > best.y) best = w;
        }
        best.active = true;
        best.typed = newBuffer.length;
      }
    }

    state = state.copyWith(
      words: words,
      inputBuffer: newBuffer,
      errors: state.errors + 1,
      totalChars: state.totalChars + 1,
    );
  }

  void deleteChar() {
    if (!state.isPlaying || state.finished) return;
    if (state.inputBuffer.isEmpty) return;

    final buffer = state.inputBuffer.substring(0, state.inputBuffer.length - 1);
    final words = [...state.words];
    for (final w in words) {
      w.active = false;
    }

    if (buffer.isNotEmpty) {
      final matches = words.where((w) => w.text.startsWith(buffer)).toList();
      if (matches.isNotEmpty) {
        var best = matches.first;
        for (final w in matches) {
          if (w.y > best.y) best = w;
        }
        best.active = true;
        best.typed = buffer.length;
      }
    }

    state = state.copyWith(words: words, inputBuffer: buffer);
  }

  void _reportProgress() {
    final minutes = _elapsedSeconds / 60.0;
    final wpm = minutes <= 0 ? 0.0 : (state.totalChars / 5.0) / minutes;
    final displayName = _ref.read(currentUserProvider).value?.displayName ?? '';
    final snapshot = <String, dynamic>{
      'progress': state.progress,
      'currentIndex': state.currentWordIndex,
      'wpm': wpm,
      'score': state.currentWordIndex,
      'errors': state.errors,
      'finished': state.finished,
      'displayName': displayName,
    };

    if (_isLan && _ref.read(offlineRoomControllerProvider).matchSession != null) {
      final isHost = _ref.read(offlineRoomControllerProvider).isHost;
      final notifier = _ref.read(offlineRoomControllerProvider.notifier);
      if (isHost) {
        unawaited(notifier.hostReportProgress(snapshot));
      } else {
        unawaited(notifier.sendProgress(snapshot));
      }
      return;
    }

    final matchRepo = _ref.read(matchRepositoryProvider);
    final userId = _ref.read(currentUserProvider).value?.id;
    if (_matchId == null || userId == null) return;

    matchRepo.updatePlayerState(
      _matchId!,
      userId: userId,
      snapshot: MatchSnapshot(
        displayName: displayName,
        progress: state.progress,
        currentIndex: state.currentWordIndex,
        errors: state.errors,
        wpm: wpm,
        finished: state.finished,
        score: state.currentWordIndex,
      ),
    );
  }

  void watchRival(Match? match) {
    if (match == null) return;
    final userId = _ref.read(currentUserProvider).value?.id;

    PlayerState? leader;
    for (final e in match.players.entries) {
      if (e.key == userId) continue;
      if (leader == null || e.value.progress > leader.progress) {
        leader = e.value;
      }
    }
    if (leader != null) {
      state = state.copyWith(rivalProgress: leader.progress);
    }
  }

  void watchLanState(Map<String, Map<String, dynamic>> liveState, String myDeviceId) {
    if (liveState.isEmpty) return;
    double best = 0;
    bool found = false;
    for (final entry in liveState.entries) {
      if (entry.key == myDeviceId) continue;
      final progress = (entry.value['progress'] as num?)?.toDouble() ?? 0.0;
      if (!found || progress > best) {
        best = progress;
        found = true;
      }
    }
    if (found) {
      state = state.copyWith(rivalProgress: best);
    }
  }

  String? _roomIdToClose() =>
      _ref.read(matchmakingControllerProvider).roomId ??
      _ref.read(roomControllerProvider).room?.id;

  Future<void> _finish() async {
    _ticker?.cancel();
    _frameTimer?.cancel();
    final total = state.totalChars;
    final acc = total == 0 ? 0.0 : (total - state.errors) / total;
    state = state.copyWith(
      phase: SprintPhase.finished,
      finished: true,
      accuracy: acc,
      wpm: _elapsedSeconds == 0
          ? 0.0
          : (total / 5.0) / (_elapsedSeconds / 60.0),
    );

    if (_isLan && _ref.read(offlineRoomControllerProvider).matchSession != null) {
      final isHost = _ref.read(offlineRoomControllerProvider).isHost;
      final notifier = _ref.read(offlineRoomControllerProvider.notifier);
      final displayName = _ref.read(currentUserProvider).value?.displayName ?? '';
      final snapshot = <String, dynamic>{
        'progress': state.progress,
        'currentIndex': state.currentWordIndex,
        'wpm': state.wpm,
        'score': state.currentWordIndex,
        'errors': state.errors,
        'finished': true,
        'displayName': displayName,
        'finishTimestamp': DateTime.now().millisecondsSinceEpoch,
      };
      if (isHost) {
        unawaited(notifier.hostReportFinish(snapshot));
      } else {
        unawaited(notifier.sendFinish(snapshot));
      }
      return;
    }

    final userId = _ref.read(currentUserProvider).value?.id;
    final matchRepo = _ref.read(matchRepositoryProvider);
    if (_matchId != null && userId != null) {
      await matchRepo.updatePlayerState(
        _matchId!,
        userId: userId,
        snapshot: MatchSnapshot(
          displayName: _ref.read(currentUserProvider).value?.displayName ?? '',
          progress: state.progress,
          currentIndex: state.currentWordIndex,
          errors: state.errors,
          wpm: state.wpm,
          finished: true,
          finishTimestamp: DateTime.now().millisecondsSinceEpoch,
          score: state.currentWordIndex,
        ),
      );
      final resolved = await matchRepo.resolveWinner(
        _matchId!,
        userId: userId,
        mode: GameMode.sprint,
      );
      if (resolved != null || _allFinished()) {
        await matchRepo.finishMatch(_matchId!, roomId: _roomIdToClose());
      }
    }
  }

  bool _allFinished() {
    final match = _ref.read(activeMatchProvider).value;
    if (match == null) return false;
    return match.players.values.every((p) => p.finished);
  }

  Future<void> quit() async {
    _ticker?.cancel();
    _frameTimer?.cancel();
    if (_isLan && _ref.read(offlineRoomControllerProvider).matchSession != null) {
      final notifier = _ref.read(offlineRoomControllerProvider.notifier);
      final isHost = _ref.read(offlineRoomControllerProvider).isHost;
      if (!isHost) {
        unawaited(notifier.sendQuit());
      }
      state = state.copyWith(phase: SprintPhase.finished, finished: true);
      return;
    }
    final matchRepo = _ref.read(matchRepositoryProvider);
    final userId = _ref.read(currentUserProvider).value?.id;
    if (_matchId != null) {
      if (userId != null) {
        await matchRepo.updatePlayerState(
          _matchId!,
          userId: userId,
          snapshot: MatchSnapshot(
            displayName: _ref.read(currentUserProvider).value?.displayName ?? '',
            progress: state.progress,
            currentIndex: state.currentWordIndex,
            errors: state.errors,
            wpm: state.wpm,
            finished: true,
            finishTimestamp: DateTime.now().millisecondsSinceEpoch,
            score: state.currentWordIndex,
          ),
        );
        final resolved = await matchRepo.resolveWinner(
          _matchId!,
          userId: userId,
          mode: GameMode.sprint,
        );
        if (resolved != null || _allFinished()) {
          await matchRepo.finishMatch(_matchId!, roomId: _roomIdToClose());
        }
      }
    }
    state = state.copyWith(phase: SprintPhase.finished, finished: true);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _frameTimer?.cancel();
    super.dispose();
  }
}

final sprintControllerProvider =
    StateNotifierProvider<SprintController, SprintState>(
  (ref) => SprintController(ref),
);
