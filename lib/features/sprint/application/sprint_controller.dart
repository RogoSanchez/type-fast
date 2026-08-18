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

enum SprintPhase { countdown, playing, finished }

/// Una palabra cayendo por la pantalla.
class FallingWord {
  FallingWord({
    required this.text,
    required this.x,
    required this.speed,
  });

  final String text;
  final double x; // posición horizontal 0..1
  final double speed; // fracción de pantalla recorrida por segundo
  double y = 0; // posición vertical 0..1
  int typed = 0; // caracteres correctos tecleados
  bool active = false; // es la palabra objetivo actual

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
  final int currentWordIndex; // palabras completadas
  final int totalChars;
  final int errors;
  final double wpm;
  final double accuracy; // 0.0 - 1.0
  final int timeLeft;
  final int duration;
  final double rivalProgress;
  final bool finished;

  /// `true` cuando la partida es una práctica local (1 jugador, sin red).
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

  List<String> _pool = [];
  int _spawnIndex = 0;
  double _elapsedFrames = 0;
  double _nextSpawnAt = 0.8;

  /// Reinicia el controlador a un estado de partida nueva (countdown).
  /// Evita que el `finished` de una partida anterior provoque redirecciones
  /// espurias al resultado cuando aún no ha empezado la siguiente.
  void reset() {
    _ticker?.cancel();
    _frameTimer?.cancel();
    _matchId = null;
    _pool = [];
    _spawnIndex = 0;
    _elapsedSeconds = 0;
    _elapsedFrames = 0;
    state = const SprintState(phase: SprintPhase.countdown);
  }

  /// Arranca la partida con la lista de palabras del nodo `activeMatches`.
  Future<void> start(Match match) async {
    final userId = _ref.read(currentUserProvider).value?.id;
    if (userId == null) return;

    // Este controlador SOLO maneja la variante sellada de sprint: cualquier
    // otro modo (duel/basta) no puede arrancar aquí.
    if (match is! SprintMatch) return;

    // Nunca iniciar sobre una partida ya terminada.
    if (match.isFinished) return;

    _matchId = match.matchId;
    // El `wordList` viene del nodo `activeMatches` (compartido por ambos
    // jugadores) y ya es aleatorio de origen. NO se debe re-mezclar en el
    // cliente: un shuffle local haría que cada jugador recibiera las mismas
    // palabras pero en distinto orden, rompiendo la paridad del modo Sprint.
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

    // Countdown de 3s para que ambos jugadores empiecen juntos.
    _ticker?.cancel();
    _elapsedSeconds = 0;
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) => _onTick());
  }

  /// Arranca una sesión de práctica local (1 jugador, sin Firebase).
  ///
  /// Replica el arranque de [start] con las [words] recibidas, pero fuerza
  /// `_matchId = null`: así `_reportProgress`, `_finish`, `resolveWinner` y
  /// `_closeRoom` quedan inactivos (todos guardan con `_matchId == null`) y la
  /// práctica nunca escribe en red, aunque el jugador venga de una partida
  /// online con `_matchId` stale.
  void startPractice(List<String> words, int duration) {
    _ticker?.cancel();
    _frameTimer?.cancel();
    _matchId = null; // garantía anti-fuga: nunca escribir a una partida previa.
    _pool = List.of(words);
    if (_pool.isEmpty) _pool = const ['hola', 'mundo', 'tecla', 'veloz'];
    _spawnIndex = 0;
    _elapsedSeconds = 0;
    _elapsedFrames = 0;

    state = SprintState(
      phase: SprintPhase.countdown,
      isPractice: true,
      timeLeft: duration,
      duration: duration,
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

    // Mover hacia abajo.
    for (final w in words) {
      w.y += w.speed * dt;
    }
    // Eliminar las que llegaron al fondo o se completaron.
    words.removeWhere((w) => w.y >= 1.0 || w.complete);

    // Spawn programado.
    if (_elapsedFrames >= _nextSpawnAt) {
      final word = _nextWord();
      if (word != null) words.add(word);
      _nextSpawnAt += 1.4;
    }

    // Si la palabra activa desapareció (se cayó), limpiar buffer.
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
    // El `x` se acota según la longitud de la palabra para que el chip
    // nunca se salga por el borde derecho de la pantalla: las palabras
    // largas arrancan más a la izquierda.
    final safeX = 0.05 + _rand.nextDouble() * (0.90 - 0.045 * text.length);
    return FallingWord(
      text: text,
      x: safeX.clamp(0.05, 0.75),
      speed: 0.12 + _rand.nextDouble() * 0.18,
    );
  }

  /// Procesa un carácter tecleado por el jugador.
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

    // Activar la palabra candidata más cercana al fondo.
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
    // Colapsar el buffer al mayor prefijo coincidente con alguna palabra.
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

  /// Backspace: borra el último carácter del buffer.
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
    final matchRepo = _ref.read(matchRepositoryProvider);
    final userId = _ref.read(currentUserProvider).value?.id;
    if (_matchId == null || userId == null) return;

    // WPM estándar: 5 caracteres = 1 palabra, proyectado a 60s.
    final minutes = _elapsedSeconds / 60.0;
    final wpm = minutes <= 0 ? 0.0 : (state.totalChars / 5.0) / minutes;

    matchRepo.updatePlayerState(
      _matchId!,
      userId: userId,
      snapshot: MatchSnapshot(
        displayName: _ref.read(currentUserProvider).value?.displayName ?? '',
        progress: state.progress,
        currentIndex: state.currentWordIndex,
        errors: state.errors,
        wpm: wpm,
        finished: state.finished,
        score: state.currentWordIndex,
      ),
    );
  }

  /// Observa el nodo de la partida para ver al rival más fuerte (el líder).
  /// Con varios jugadores, elige al de mayor progreso (no al primero que
  /// aparezca) para mostrar el oponente a batir.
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

  /// Id de la sala a cerrar al terminar la partida.
  ///
  /// ACOPLAMIENTO lobby → partida: el `roomId` puede venir de dos flujos.
  ///  - Flujo viejo (auto-matchmaking): `matchmakingControllerProvider.roomId`,
  ///    donde `findMatch()` guarda la sala efímera que emparejó a los rivales.
  ///  - Flujo nuevo (salas del lobby): `roomControllerProvider.room?.id`, que
  ///    es la sala persistente donde el host pulsó "Iniciar partida". Aquí el
  ///    `MatchmakingController` nunca llega a enterarse de la sala, así que su
  ///    `roomId` es siempre null y se cae al id de la sala actual.
  /// Es solo una limpieza (borrar `rooms/{roomId}` tras marcar la partida como
  /// `finished`); si ambos son null no se borra nada y la partida se cierra
  /// igualmente.
  String? _roomIdToClose() =>
      _ref.read(matchmakingControllerProvider).roomId ??
      _ref.read(roomControllerProvider).room?.id;

  void _finish() {
    _ticker?.cancel();
    _frameTimer?.cancel();
    final total = state.totalChars;
    final acc = total == 0 ? 1.0 : (total - state.errors) / total;
    state = state.copyWith(
      phase: SprintPhase.finished,
      finished: true,
      accuracy: acc,
      wpm: _elapsedSeconds == 0
          ? 0.0
          : (total / 5.0) / (_elapsedSeconds / 60.0),
    );

    final userId = _ref.read(currentUserProvider).value?.id;
    final matchRepo = _ref.read(matchRepositoryProvider);
    if (_matchId != null && userId != null) {
      // Reportar el estado final (finished: true, WPM/errores reales) para
      // que el rival vea el resultado definitivo y pueda resolverse el ganador.
      matchRepo.updatePlayerState(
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
      // Determinar el ganador de forma autoritativa (transacción).
      unawaited(matchRepo.resolveWinner(
        _matchId!,
        userId: userId,
        mode: GameMode.sprint,
      ));
    }

    if (_matchId != null) {
      // Cerrar también la sala asociada para que el matchmaking no la reencuentre.
      matchRepo.finishMatch(_matchId!, roomId: _roomIdToClose());
    }
  }

  /// Abandona la partida de forma limpia (cierra timers y la sala).
  void quit() {
    _ticker?.cancel();
    _frameTimer?.cancel();
    final matchRepo = _ref.read(matchRepositoryProvider);
    final userId = _ref.read(currentUserProvider).value?.id;
    if (_matchId != null) {
      if (userId != null) {
        matchRepo.updatePlayerState(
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
        unawaited(matchRepo.resolveWinner(
          _matchId!,
          userId: userId,
          mode: GameMode.sprint,
        ));
      }
      matchRepo.finishMatch(_matchId!, roomId: _roomIdToClose());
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
