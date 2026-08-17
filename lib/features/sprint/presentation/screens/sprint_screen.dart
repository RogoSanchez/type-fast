import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:type_fast/l10n/l10n.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_background.dart';
import '../../../../core/widgets/neo_bar.dart';
import '../../../../core/widgets/neo_hero_text.dart';
import '../../application/sprint_controller.dart';
import '../../../matchmaking/application/practice_config.dart';
import '../../../matchmaking/application/practice_launcher.dart';
import '../../../matchmaking/application/matchmaking_controller.dart';
import '../../../matchmaking/domain/entities/game_mode.dart';
import '../../../matchmaking/domain/entities/match.dart';
import '../../../matchmaking/domain/entities/player_state.dart';
import '../widgets/danger_zone_line.dart';
import '../widgets/falling_word_text.dart';
import '../widgets/live_opponent_row.dart';

/// Pantalla de juego del modo Contrarreloj (Sprint 60s) con palabras cayendo,
/// rediseñada según `sprint_gameplay/code.html`:
///
/// - Fondo de puntos (dot-grid).
/// - Barra de progreso del rival en coral con borde negro.
/// - HUD de estadísticas (WORDS / ERRORS / ACCURACY) en tarjetas "sticker".
/// - Palabras cayendo en gris tenue; la palabra activa cae resaltada en cian
///   con las letras tecleadas "rellenas" (sin caja hero separada).
/// - Línea "Danger Zone" punteada en el borde inferior.
class SprintScreen extends ConsumerStatefulWidget {
  const SprintScreen({super.key, this.practice = false, this.practiceConfig});

  /// `true` cuando la pantalla se usa para una práctica local (1 jugador).
  final bool practice;

  /// Configuración de la práctica (tiempo y, en duelo, dirección/categoría).
  final PracticeConfig? practiceConfig;

  @override
  ConsumerState<SprintScreen> createState() => _SprintScreenState();
}

class _SprintScreenState extends ConsumerState<SprintScreen> {
  final _inputCtrl = TextEditingController();
  final _focusNode = FocusNode();
  String _lastText = '';
  bool _started = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_boot);
  }

  Future<void> _boot() async {
    // Reinicia el estado del juego por si quedó en "finished" de la partida
    // anterior; de lo contrario el primer build redirigiría al resultado.
    final notifier = ref.read(sprintControllerProvider.notifier);
    notifier.reset();

    if (widget.practice) {
      final cfg =
          widget.practiceConfig ?? PracticeConfig.forMode(GameMode.sprint);
      final words = await buildSprintWords(ref.read(wordBankProvider), cfg);
      if (!mounted) return;
      _started = true;
      notifier.startPractice(words, cfg.timerSeconds);
      return;
    }

    final match = await ref.read(activeMatchProvider.future).then((m) => m);
    if (!mounted) return;
    if (match == null || match.isFinished) {
      context.go('/');
      return;
    }
    _started = true;
    notifier.start(match);
  }

  void _onInputChanged(String text) {
    final ctrl = ref.read(sprintControllerProvider.notifier);
    if (text.length > _lastText.length) {
      ctrl.typeCharacter(text[_lastText.length]);
    } else if (text.length < _lastText.length) {
      ctrl.deleteChar();
    }
    _lastText = text;

    final game = ref.read(sprintControllerProvider);
    if (game.inputBuffer.isEmpty && text.isNotEmpty) {
      _inputCtrl.clear();
      _lastText = '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(sprintControllerProvider);
    final isPractice = widget.practice;

    // En práctica no hay rivales ni partida en red: se neutraliza la
    // dependencia de `activeMatchProvider` (evita rivales fantasma de una
    // partida online anterior y redirecciones espurias).
    Match? liveMatch;
    String? myUid;
    if (!isPractice) {
      liveMatch = ref.watch(activeMatchProvider).value;
      myUid = ref.watch(currentUserProvider).value?.id;

      // Actualizar progreso del rival en cada snapshot.
      ref.listen(activeMatchProvider, (prev, next) {
        ref.read(sprintControllerProvider.notifier).watchRival(next.value);
      });
    }

    if (game.phase == SprintPhase.finished && _started) {
      Future.microtask(() {
        if (!context.mounted) return;
        if (isPractice) {
          context.go('/practice-result', extra: _practiceArgs());
        } else {
          context.go('/result');
        }
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: NeoBackground(
        mode: NeoBgMode.dots,
        spacing: 20,
        color: AppColors.outlineVariant,
        child: SafeArea(
          child: Column(
            children: [
              _buildRivalSection(game, match: liveMatch, myUid: myUid),
              const SizedBox(height: 8),
              Expanded(
                child: game.phase == SprintPhase.countdown
                    ? _buildCountdown(game)
                    : _buildPlayfield(game),
              ),
              // Campo invisible que captura el teclado (físico y virtual).
              SizedBox(
                height: 1,
                child: Opacity(
                  opacity: 0,
                  child: TextField(
                    controller: _inputCtrl,
                    focusNode: _focusNode,
                    autofocus: true,
                    enableSuggestions: false,
                    autocorrect: false,
                    textInputAction: TextInputAction.none,
                    inputFormatters: [
                      FilteringTextInputFormatter.deny(RegExp(r'\s')),
                    ],
                    onChanged: _onInputChanged,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Clasificación en vivo de los rivales (quita la barra única "1 vs 1") ─
  Widget _buildRivalSection(
    SprintState game, {
    required Match? match,
    required String? myUid,
  }) {
    final timeLeft = game.timeLeft;
    final opponents = _opponents(match, myUid);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.sprintScreenClassification,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                  color: AppColors.secondary,
                ),
              ),
              Text(
                context.l10n.sprintScreenTimeLeft(timeLeft),
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final opp in opponents) ...[
            LiveOpponentRow(player: opp.value, name: opp.value.displayName),
            const SizedBox(height: 6),
          ],
          if (opponents.isEmpty)
            SizedBox(
              height: 32,
              child: NeoBar(
                progress: game.rivalProgress,
                fillColor: AppColors.secondary,
                height: 24,
                fillLabel: context.l10n.sprintScreenRivalProgress(
                  (game.rivalProgress * 100).round(),
                ),
                fillForeground: AppColors.onSecondary,
              ),
            ),
        ],
      ),
    );
  }

  /// Los rivales con mayor progreso (Top 3), para alimentar la clasificación.
  List<MapEntry<String, PlayerState>> _opponents(Match? match, String? myUid) {
    if (match == null) return const [];
    final list = match.players.entries.where((e) => e.key != myUid).toList()
      ..sort((a, b) => b.value.progress.compareTo(a.value.progress));
    return list.take(3).toList();
  }

  Widget _buildCountdown(SprintState game) {
    return Center(
      child: NeoHeroText(
        '${game.timeLeft}',
        fontSize: 96,
        color: AppColors.primaryContainer,
        italic: false,
        shadow: 6,
      ),
    );
  }

  // ── Área de juego ────────────────────────────────────────────────────────
  Widget _buildPlayfield(SprintState game) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            // Palabras cayendo; la activa se resalta en cian.
            for (final word in game.words)
              Positioned(
                left: _clampWordLeft(word, w, context),
                top: word.y * h,
                child: FallingWordText(word: word, active: word.active),
              ),
            // Línea de peligro inferior.
            Positioned(bottom: 4, left: 0, right: 0, child: DangerZoneLine()),
          ],
        );
      },
    );
  }

  /// Mide el ancho de la palabra y recorta `left` para que no se salga por
  /// el borde derecho.
  double _clampWordLeft(FallingWord word, double w, BuildContext context) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: word.text,
        style: const TextStyle(
          fontFamily: 'JetBrains Mono',
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final maxLeft = (w - textPainter.width).clamp(0.0, w);
    return (word.x * w).clamp(0.0, maxLeft);
  }

  /// Carga útil de la práctica para pasar al resultado (re-play / volver).
  PracticeRouteArgs _practiceArgs() => PracticeRouteArgs(
    mode: GameMode.sprint,
    config: widget.practiceConfig ?? PracticeConfig.forMode(GameMode.sprint),
  );

  @override
  void dispose() {
    _inputCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }
}
