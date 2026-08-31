import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:type_fast/l10n/l10n.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_bar.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../core/widgets/neo_hero_text.dart';
import '../../application/sprint_boot_controller.dart';
import '../../application/sprint_controller.dart';
import '../../application/sprint_leaderboard.dart';
import '../../../matchmaking/application/practice_config.dart';
import '../../../matchmaking/application/matchmaking_controller.dart';
import '../../../matchmaking/domain/entities/game_mode.dart';
import '../../../matchmaking/domain/entities/player_state.dart';
import '../../../offline/application/offline_room_controller.dart';
import '../../../offline/application/offline_providers.dart';
import '../widgets/danger_zone_line.dart';
import '../widgets/falling_word_text.dart';
import '../widgets/live_opponent_row.dart';
import '../../../matchmaking/presentation/widgets/host_disconnect_guard.dart';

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

  /// `true` en cuanto el arranque de ESTA pantalla terminó.
  ///
  /// No puede vivir en `SprintState`: el controller es global y sobrevive a la
  /// partida anterior, así que al entrar a una nueva su estado sigue diciendo
  /// `finished` hasta que el arranque (asíncrono, por microtask) lo reinicia.
  /// Sin este flag el PRIMER build ya saltaría a `/result` con el resultado
  /// viejo, en vez de jugar la partida nueva.
  bool _booted = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_boot);
  }

  Future<void> _boot() async {
    final outcome = await ref.read(sprintBootControllerProvider).boot(
          practice: widget.practice,
          practiceConfig: widget.practiceConfig,
        );

    if (!mounted) return;
    if (outcome == SprintBootOutcome.invalidMatch) {
      context.go('/');
      return;
    }
    setState(() => _booted = true);
  }

  /// El campo de captura solo entrega su texto al controller; este sintetiza
  /// las pulsaciones y responde si hay que vaciarlo (palabra completada o
  /// buffer reiniciado tras un error).
  void _onInputChanged(String text) {
    final clear = ref.read(sprintControllerProvider.notifier).onRawInput(text);
    if (clear) _inputCtrl.clear();
  }

  /// Vuelve a levantar el teclado tras cerrarlo por accidente.
  ///
  /// Cerrar el teclado NO siempre le quita el foco al campo: cuando lo
  /// conserva, `requestFocus` es un no-op y hay que pedirle al motor que lo
  /// muestre otra vez; si además perdió el foco, basta con recuperarlo.
  void _reopenKeyboard() {
    if (_focusNode.hasFocus) {
      SystemChannels.textInput.invokeMethod<void>('TextInput.show');
    } else {
      _focusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    // El campo que captura las pulsaciones es invisible: si el teclado se
    // cierra (gesto de retroceso, botón "ocultar"…) no queda NADA que tocar
    // para reabrirlo y la partida se vuelve injugable. `viewInsets.bottom` es
    // 0 solo cuando el teclado está totalmente recogido.
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final game = ref.watch(sprintControllerProvider);
    final isPractice = widget.practice;
    final lanSession = ref.watch(offlineRoomControllerProvider).matchSession;
    final isLan = lanSession != null && !isPractice;

    // LAN offline: usa liveState del host, no Firebase
    if (isLan) {
      final myDeviceId = ref.watch(deviceIdentityProvider).value?.deviceId;
      ref.listen(offlineRoomControllerProvider.select((s) => s.liveState), (prev, next) {
        if (myDeviceId != null) ref.read(sprintControllerProvider.notifier).watchLanState(next, myDeviceId);
      });
      // Resultado autoritativo LAN
      final lanResult = ref.watch(offlineRoomControllerProvider.select((s) => s.gameResult));
      if (game.phase == SprintPhase.finished && _booted) {
        if (lanResult != null) {
          Future.microtask(() { if (context.mounted) context.go('/offline/result', extra: lanResult); });
        } else {
          // Espera al host (evita navegar antes del veredicto)
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      // Conexión perdida LAN
      final connectionLost = ref.watch(offlineRoomControllerProvider.select((s) => s.connectionLost));
      if (connectionLost) {
        return Scaffold(body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.cloud_off, size:48), const SizedBox(height:16), Text(context.l10n.lanConnectionLost) ])));
      }
    }

    // En práctica no hay rivales ni partida en red: se neutraliza la
    // dependencia de `activeMatchProvider` (evita rivales fantasma de una
    // partida online anterior y redirecciones espurias).
    var opponents = const <PlayerState>[];
    if (!isPractice && !isLan) {
      opponents = ref.watch(sprintLeaderboardProvider);

      // Actualizar progreso del rival en cada snapshot.
      ref.listen(activeMatchProvider, (prev, next) {
        ref.read(sprintControllerProvider.notifier).watchRival(next.value);
      });
    }

    if (game.phase == SprintPhase.finished && _booted && !isLan) {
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

    return HostDisconnectGuard(
      enabled: !isPractice && !isLan,
      child: Scaffold(
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        floatingActionButton: keyboardOpen
            ? null
            : NeoButton(
                label: "",
                icon: Icons.keyboard_alt_outlined,
                backgroundColor: AppColors.primaryContainer,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                onPressed: _reopenKeyboard,
              ),
        body:  SafeArea(
          child: Column(
            children: [
              _buildRivalSection(game, opponents: opponents),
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
    required List<PlayerState> opponents,
  }) {
    final timeLeft = game.timeLeft;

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
            LiveOpponentRow(player: opp, name: opp.displayName),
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
