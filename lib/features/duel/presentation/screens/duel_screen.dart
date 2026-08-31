import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:type_fast/l10n/l10n.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/translation_dictionary.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../core/widgets/neo_hero_text.dart';
import '../../../matchmaking/application/matchmaking_controller.dart';
import '../../../matchmaking/application/practice_config.dart';
import '../../../matchmaking/domain/entities/game_mode.dart';
import '../../../matchmaking/presentation/widgets/glitch_title.dart';
import '../../../matchmaking/presentation/widgets/host_disconnect_guard.dart';
import '../../../offline/application/offline_room_controller.dart';
import '../../../offline/application/offline_providers.dart';
import '../../application/duel_boot_controller.dart';
import '../../application/duel_controller.dart';
import '../../application/duel_result_gate.dart';

/// Pantalla de juego del modo Duelo de Traducción.

class DuelScreen extends ConsumerStatefulWidget {
  const DuelScreen({super.key, this.practice = false, this.practiceConfig});

  final bool practice;

  final PracticeConfig? practiceConfig;

  @override
  ConsumerState<DuelScreen> createState() => _DuelScreenState();
}

class _DuelScreenState extends ConsumerState<DuelScreen> {
  final _inputCtrl = TextEditingController();
  final _focusNode = FocusNode();

  /// `true` en cuanto el arranque de ESTA pantalla terminó.
  ///
  /// No puede vivir en `DuelState`: el controller es global y sobrevive a la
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
    final outcome = await ref.read(duelBootControllerProvider).boot(
          practice: widget.practice,
          practiceConfig: widget.practiceConfig,
        );

    if (!mounted) return;
    if (outcome == DuelBootOutcome.invalidMatch) {
      context.go('/');
      return;
    }
    setState(() => _booted = true);
  }

  void _submit(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return;
    ref.read(duelControllerProvider.notifier).submit(text);
    _inputCtrl.clear();
    if (mounted) _focusNode.requestFocus();
  }

  /// Cambia la palabra actual: no acierta ni falla, cuenta un "cambio" que
  /// actúa como desempate del modo duelo.
  void _skip() {
    ref.read(duelControllerProvider.notifier).skip();
    _inputCtrl.clear();
    if (mounted) _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(duelControllerProvider);
    final isPractice = widget.practice;
    final lanSession = ref.watch(offlineRoomControllerProvider).matchSession;
    final isLan = lanSession != null && !isPractice;

    if (isLan) {
      final myDeviceId = ref.watch(deviceIdentityProvider).value?.deviceId;
      ref.listen(offlineRoomControllerProvider.select((s) => s.liveState), (prev, next) {
        if (myDeviceId != null) ref.read(duelControllerProvider.notifier).watchLanState(next, myDeviceId);
      });
      final lanResult = ref.watch(offlineRoomControllerProvider.select((s) => s.gameResult));
      if (game.phase == DuelPhase.finished && _booted) {
        if (lanResult != null) {
          Future.microtask(() { if (context.mounted) context.go('/offline/result', extra: lanResult); });
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        // Reutiliza la pantalla de esperando jugadores del modo online.
        return Scaffold(
          backgroundColor: AppColors.surfaceContainerLowest,
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: GlitchTitle(label: context.l10n.duelWaitingPlayers),
              ),
            ),
          ),
        );
      }
    }

    // En práctica no hay rivales ni partida en red: se neutraliza la
    // dependencia de `activeMatchProvider` (evita rivales fantasma y bloqueos
    // de espera de una partida online anterior).
    var canShowResult = false;
    if (!isPractice && !isLan) {
      canShowResult = ref.watch(duelCanShowResultProvider);

      ref.listen(activeMatchProvider, (prev, next) {
        ref.read(duelControllerProvider.notifier).watchRival(next.value);
      });
    }

    if (game.phase == DuelPhase.finished && _booted && !isLan) {
      // En práctica cerramos directo al resultado local, sin esperar rivales.
      if (isPractice) {
        Future.microtask(() {
          if (context.mounted) {
            context.go('/practice-result', extra: _practiceArgs());
          }
        });
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }
      // Solo navegamos al resultado cuando todos los jugadores terminaron
      // (o ya hay ganador resuelto). Si el rival sigue jugando, esperamos.
      if (canShowResult) {
        Future.microtask(() {
          if (context.mounted) context.go('/result');
        });
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      return Scaffold(
        backgroundColor: AppColors.surfaceContainerLowest,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: GlitchTitle(label: context.l10n.duelWaitingPlayers),
            ),
          ),
        ),
      );
    }

    return HostDisconnectGuard(
      enabled: !widget.practice && !isLan,
      child: Scaffold(
        backgroundColor: AppColors.surfaceContainerLowest,
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              _buildHeader(game),
              Expanded(
                child: game.phase == DuelPhase.countdown
                    ? _buildCountdown(game)
                    : _buildPlayfield(game),
              ),
              const SizedBox(height: 8),
              // _buildStats(game, match: liveMatch, myUid: myUid),
              const SizedBox(height: 16),
              _buildInputField(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  /// Carga útil de la práctica para pasar al resultado (re-play / volver).
  PracticeRouteArgs _practiceArgs() => PracticeRouteArgs(
        mode: GameMode.duel,
        config: widget.practiceConfig ?? PracticeConfig.forMode(GameMode.duel),
      );

  // ── Barra superior: TYPER_STRIKE + temporizador + rival ────────────────
  Widget _buildHeader(DuelState game) {    final timeLeft = game.timeLeft;
    final low = timeLeft <= 5 && game.isPlaying;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          bottom: BorderSide(color: AppColors.stroke, width: 4),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.translate, size: 26, color: AppColors.primary),
          const SizedBox(width: 10),
          Text(
            context.l10n.duelTitle,
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 20,
              fontWeight: FontWeight.w800,
              fontStyle: FontStyle.italic,
              letterSpacing: -0.5,
              color: AppColors.primary,
            ),
          ),
          const Spacer(),
          NeoBox(
            color: AppColors.surface,
            offset: 0,
            borderWidth: 4,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timer, size: 20, color: AppColors.error),
                const SizedBox(width: 8),
                Text(
                  context.l10n.duelTimer(timeLeft.toString().padLeft(2, '0')),
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: low ? AppColors.error : AppColors.secondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountdown(DuelState game) {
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

  // ── Arena de traducción ───────────────────────────────────────────────
  Widget _buildPlayfield(DuelState game) {
    final round = game.currentRound;
    final progress = game.progress;
    // Ronda mostrada al usuario (1-based); si no hay ronda, 0/0.
    final current = game.rounds.isEmpty ? 0 : (game.roundIndex + 1);
    final total = game.rounds.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Stack(
          children: [
            NeoBox(
              color: AppColors.surface,
              offset: 8,
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.l10n.duelRound(current, total),
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                      color: AppColors.outline,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (round != null && round.category.isNotEmpty)
                    Text(
                      TranslationDictionary.categoryLabel(round.category)
                          .toUpperCase(),
                      style: const TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: AppColors.tertiary,
                      ),
                    ),
                  const SizedBox(height: 24),
                  // La palabra a traducir.
                  round == null
                      ? Text(
                          context.l10n.duelNoWords,
                          style: const TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.onSurfaceVariant,
                          ),
                        )
                      : NeoBox(
                          color: AppColors.background,
                          offset: 4,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 20,
                          ),
                          child: Text(
                            round.prompt,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 40,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1,
                              color: AppColors.primaryContainer,
                            ),
                          ),
                        ),
                  const SizedBox(height: 16),
                  Text(
                    game.direction.instruction,
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                      color: game.complete
                          ? AppColors.success
                          : AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            // Barra de progreso en el borde inferior de la arena.
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 14,
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(
                    top: BorderSide(color: AppColors.stroke, width: 4),
                  ),
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: progress,
                    child: const ColoredBox(color: AppColors.primaryContainer),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Campo de entrada de la traducción + botón de cambio de palabra ───
  Widget _buildInputField() {
    final canPlay = ref.watch(duelControllerProvider.select((s) => s.isPlaying));
    final skips = ref.watch(duelControllerProvider.select((s) => s.skips));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          NeoBox(
            color: AppColors.surface,
            offset: 4,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: TextField(
              controller: _inputCtrl,
              focusNode: _focusNode,
              enabled: canPlay,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.done,
              onSubmitted: _submit,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
              decoration: InputDecoration(
                hintText: context.l10n.duelInputHint,
                hintStyle: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 18,
                  color: AppColors.outline,
                ),
                border: InputBorder.none,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward, color: AppColors.primary),
                  onPressed: () => _submit(_inputCtrl.text),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 60,
            child: NeoButton(
              label: skips > 0
                  ? context.l10n.duelSkipCount(skips)
                  : context.l10n.duelDontKnow,
              icon: Icons.swap_horiz,
              expand: true,
              fontSize: 12,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.tertiary,
              onPressed: canPlay ? _skip : null,
            ),
          ),
        ],
      ),
    );
  }

  // ── Grid de estadísticas + clasificación en vivo de los rivales ─────────
  // Widget _buildStats(
  //   DuelState game, {
  //   required Match? match,
  //   required String? myUid,
  // }) {
  //   final accuracy = (game.accuracy * 100).round();
  //   final opponents = _opponents(match, myUid);

  //   return Padding(
  //     padding: const EdgeInsets.symmetric(horizontal: 16),
  //     child: Column(
  //       children: [
  //         Row(
  //           children: [
  //             Expanded(
  //               child: DuelStatCard(                  label: 'Aciertos',
  //                 value: '${game.score}',
  //                 color: AppColors.primaryContainer,
  //               ),
  //             ),
  //             const SizedBox(width: 8),
  //             Expanded(
  //               child: DuelStatCard(                  label: 'Errores',
  //                 value: '${game.errors}',
  //                 color: AppColors.error,
  //               ),
  //             ),
  //             const SizedBox(width: 8),
  //             Expanded(
  //               child: DuelStatCard(                  label: 'Cambios',
  //                 value: '${game.skips}',
  //                 color: AppColors.outline,
  //               ),
  //             ),
  //             const SizedBox(width: 8),
  //             Expanded(
  //               child: DuelStatCard(                  label: 'Precisión',
  //                 value: '$accuracy%',
  //                 color: AppColors.secondary,
  //               ),
  //             ),
  //           ],
  //         ),
  //         if (opponents.isNotEmpty) ...[
  //           const SizedBox(height: 8),
  //           for (final opp in opponents)
  //             DuelOppRow(player: opp.value, name: opp.value.displayName),
  //         ],
  //       ],
  //     ),
  //   );
  // }
}
