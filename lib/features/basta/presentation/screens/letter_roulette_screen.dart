import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/audio/roulette_sound_player.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../l10n/l10n.dart';
import '../../application/basta_controller.dart';
import '../../application/basta_countdown.dart';
import '../../application/basta_spin_controller.dart';
import '../../application/letter_roulette.dart';

/// Vista de la fase [BastaPhase.letter]: la ruleta que elige la letra.
///
///
/// La animación es **compartida y determinista**:
///  - El **host** pulsa "Girar" → [LetterRoulette.spin] genera una semilla;
///    la publica con [BastaController.spinRoulette] (el nodo sigue en
///    'letter') y anima la rueda con esa semilla. Al terminar fija la letra
///    ([BastaController.setLetterHost]) y el juego arranca.
///  - El **no-host** recibe la semilla por el watcher ([BastaState.letterSeed])
///    y reproduce la MISMA animación (misma rotación, misma letra). Como la
///    letra es función determinista de la semilla, ambos aterrizan igual.
class LetterRouletteScreen extends ConsumerStatefulWidget {
  const LetterRouletteScreen({super.key});

  @override
  ConsumerState<LetterRouletteScreen> createState() =>
      _LetterRouletteScreenState();
}

class _LetterRouletteScreenState extends ConsumerState<LetterRouletteScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinCtrl;
  final RouletteSoundPlayer _spinSound = RouletteSoundPlayer();

  /// Semilla del último giro para el que ya se disparó el sonido: evita que
  /// un segundo evento "empezó a animar" para la MISMA semilla (p. ej. un
  /// rebuild que vuelve a comparar el mismo cambio de estado) lo reproduzca
  /// de nuevo. El sonido debe sonar exactamente una vez por giro.
  int _seedAlreadyPlayed = 0;

  @override
  void initState() {
    super.initState();
    _spinCtrl = AnimationController(
      vsync: this,
      duration: kRouletteSpinDuration,
    );
    _spinCtrl.addStatusListener((status) {
      if (status != AnimationStatus.completed || !mounted) return;
      // Corta el sonido si aún estuviera sonando: no debe seguir más allá de
      // la animación (dura ~2s, algo menos que los 2.5s del giro).
      unawaited(_spinSound.stop());
      // Terminó la animación: el controller decide qué hacer con la letra.
      ref.read(bastaSpinControllerProvider.notifier).onAnimationFinished();
    });
  }

  @override
  void dispose() {
    unawaited(_spinSound.dispose());
    _spinCtrl.dispose();
    super.dispose();
  }

  /// Rotación de la rueda en cada frame (solo la animación hace girar; en
  /// reposo la rueda se queda posada sobre la letra elegida).
  double _rotationRadians(BastaSpinState spin) {
    final seed = spin.isSpinning ? spin.seed : state.letterSeed;
    if (seed <= 0) return 0;
    final target = landingRotationRadians(seed);
    if (!spin.isSpinning) return target;
    return target * Curves.easeOutCubic.transform(_spinCtrl.value);
  }

  BastaState get state => ref.watch(bastaControllerProvider);

  /// Valor mostrado en el primer frame, antes de que
  /// `bastaCountdownProvider` emita: la cuenta atrás completa.
  static final int _initialCountdownSeconds = kRoundStartDelay.inSeconds;

  /// Letra que se muestra en el centro de la rueda (la que está bajo la
  /// flecha mientras gira; al parar, la letra elegida de la ronda).
  String _hubLetter(BastaSpinState spin) {
    if (spin.isSpinning) {
      // Durante la espera sincronizada el giro aún no ha arrancado (no se
      // revela la letra antes de tiempo): se muestra el marcador neutro.
      if (_spinCtrl.value <= 0) return '?';
      return letterAtRotation(_rotationRadians(spin));
    }
    if (state.letter.isNotEmpty) return state.letter;
    if (state.letterSeed > 0) return letterFromSeed(state.letterSeed);
    return '?';
  }


  @override
  Widget build(BuildContext context) {
    final error = state.error;

    // Toda la orquestación del giro (auto-tirada, reproducción del giro
    // remoto y fijado de la letra) vive en `BastaSpinController`. Aquí solo
    // se arranca la animación cuando el controller pasa a `animating`, con un
    // listener y no dentro del build, para no lanzar efectos al construir.
    ref.listen<BastaSpinState>(bastaSpinControllerProvider, (previous, next) {
      final startedAnimating = next.status == SpinStatus.animating &&
          previous?.status != SpinStatus.animating;
      if (startedAnimating) {
        if (_seedAlreadyPlayed != next.seed) {
          _seedAlreadyPlayed = next.seed;
          // unawaited(_spinSound.play());
        }
        _spinCtrl.forward(from: 0);
      }
    });
    final spin = ref.watch(bastaSpinControllerProvider);

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      children: [
        // Chapa de titular girada ("sticker" cómic).
        Center(
          child: Transform.rotate(
            angle: -0.05,
            child: NeoBox(
              color: AppColors.surface,
              offset: 6,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              child: Text(
                context.l10n.bastaLetterTitle.toUpperCase(),
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: AppColors.primaryContainer,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text(
            context.l10n
                .bastaRoundLabel(state.currentRound, state.totalRounds)
                .toUpperCase(),
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
              color: AppColors.tertiary,
            ),
          ),
        ),
        const SizedBox(height: 28),
        // Rueda animada (AnimatedBuilder: rota en cada frame del controller).
        AnimatedBuilder(
          animation: _spinCtrl,
          builder: (context, _) {
            return _RouletteWheel(
              size: 282,
              rotationRadians: _rotationRadians(spin),
              spinning: spin.isSpinning,
              visibleLetter: _hubLetter(spin),
            );
          },
        ),
        const SizedBox(height: 30),
        // Letra ya fijada, esperando el instante compartido de arranque
        // (`BastaScreen` retiene esta pantalla hasta entonces): sello de
        // cuenta atrás en vez de la tarjeta "gira la ruleta".
        Center(
          child: state.phase == BastaPhase.playing
              ? _CountdownStamp(
                  seconds: ref.watch(bastaCountdownProvider).valueOrNull ??
                      _initialCountdownSeconds,
                )
              : Transform.rotate(
                  angle: 0.02,
                  child: NeoBox(
                    color: AppColors.tertiary,
                    offset: 6,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    child: Text(
                      context.l10n.bastaLetterSpinPrompt.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        color: AppColors.onTertiary,
                      ),
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 28),
        if (error != null) ...[
          const SizedBox(height: 12),
          Text(
            error,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.error,
            ),
          ),
        ],
      ],
    );
  }
}

/// Sello numérico de la cuenta atrás "3-2-1" previa al arranque de la ronda:
/// mismo lenguaje visual que el sello de posición de `ResultPodiumRow`
/// (caja de acento con número mono itálico y sombra dura comic).
class _CountdownStamp extends StatelessWidget {
  const _CountdownStamp({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    return NeoBox(
      color: AppColors.primaryContainer,
      offset: 5,
      borderWidth: 4,
      width: 76,
      height: 76,
      alignment: Alignment.center,
      child: Text(
        '$seconds',
        style: const TextStyle(
          fontFamily: 'JetBrains Mono',
          fontSize: 40,
          fontWeight: FontWeight.w800,
          fontStyle: FontStyle.italic,
          color: AppColors.background,
          shadows: [
            Shadow(
              color: AppColors.shadow,
              offset: Offset(2, 2),
              blurRadius: 0,
            ),
          ],
        ),
      ),
    );
  }
}

/// Rueda de Basta: disco con segmentos del alfabeto
/// alternados, anillos concéntricos, borde negro grueso, letra en el centro y
/// flecha fija arriba. `rotationRadians` es la rotación ABSOLUTA de la rueda
/// (la calcula la pantalla desde la semilla compartida).
class _RouletteWheel extends StatelessWidget {
  const _RouletteWheel({
    required this.size,
    required this.rotationRadians,
    required this.spinning,
    required this.visibleLetter,
  });

  final double size;
  final double rotationRadians;
  final bool spinning;
  final String visibleLetter;

  @override
  Widget build(BuildContext context) {
    final letters = kRouletteAlphabet.split('');

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        // La rueda (gira con la rotación absoluta).
        SizedBox(
          width: size,
          height: size,
          child: Transform.rotate(
            angle: rotationRadians,
            child: CustomPaint(
              painter: _WheelPainter(letters: letters),
            ),
          ),
        ),
        // Letra en el centro (chapa primaria con punto negro).
        Center(
          child: IgnorePointer(
            child: Container(
              width: 88,
              height: 88,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                border: Border.all(color: AppColors.stroke, width: 4),
                shape: BoxShape.circle,
              ),
              child: Container(
                width: 70,
                height: 70,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.stroke,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  visibleLetter,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    height: 1,
                    color: AppColors.primaryContainer,
                  ),
                ),
              ),
            ),
          ),
        ),
        // Flecha fija (no rota).
        Positioned(
          top: -12,
          child: IgnorePointer(
            child: CustomPaint(
              size: const Size(34, 40),
              painter: _PointerPainter(on: spinning),
            ),
          ),
        ),
      ],
    );
  }
}

/// Disco de la ruleta: segmentos del alfabeto, anillos concéntricos y borde.
class _WheelPainter extends CustomPainter {
  const _WheelPainter({required this.letters});

  final List<String> letters;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 1.65- 6; // deja hueco al borde negro de 6px.
    const borderW = 6.0;

    // Borde negro exterior + relleno.
    canvas.drawCircle(
      center,
      radius + borderW,
      Paint()..color = AppColors.stroke,
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = AppColors.surfaceContainerHigh,
    );

    final anglePer = 2 * math.pi / letters.length;
    for (var i = 0; i < letters.length; i++) {
      final start = i * anglePer - math.pi / 2;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        anglePer,
        true,
        Paint()
          ..color =
              i.isEven ? Colors.white: AppColors.surfaceContainerLow,
      );
    }

    // Letras (upright en coords locales de la rueda, se giran con el disco).
    for (var i = 0; i < letters.length; i++) {
      final mid = i * anglePer - math.pi / 2 + anglePer / 2;
      final pos = Offset(
        center.dx + radius * 0.72 * math.cos(mid),
        center.dy + radius * 0.72 * math.sin(mid),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: letters[i],
          style: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: i.isEven ? Colors.black : Colors.white,
            shadows: const [
              Shadow(
                color: Colors.black,
                offset: Offset(1.5, 1.5),
                blurRadius: 0,
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        pos - Offset(tp.width / 2, tp.height / 2),
      );
    }

    // Anillos concéntricos interiores (detalle cómic).
    for (final inset in const [8.0, 2.0]) {
      canvas.drawCircle(
        center,
        radius * 0.89 - inset,
        Paint()
          ..color = AppColors.stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(_WheelPainter oldDelegate) =>
      oldDelegate.letters != letters;
}

/// Flecha/aguja superior de la ruleta, se ilumina al girar.
class _PointerPainter extends CustomPainter {
  const _PointerPainter({required this.on});

  final bool on;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.stroke;
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
    
  }

  @override
  bool shouldRepaint(_PointerPainter oldDelegate) => oldDelegate.on != on;
}