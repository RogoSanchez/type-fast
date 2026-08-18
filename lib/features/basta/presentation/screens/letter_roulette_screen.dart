import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';
import '../../../../core/widgets/neo_button.dart';
import '../../../../l10n/l10n.dart';
import '../../application/basta_controller.dart';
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
  bool _spinning = false;

  /// Semilla de la tirada en curso (host: la que generó; no-host: la que llegó
  /// por la red). Determina la rotación final y la letra de aterrizaje.
  int _spinSeed = 0;

  /// Semilla que este dispositivo ya animó (evita repetir la animación remota
  /// en cada rebuild mientras el watcher refresca).
  int _playedSeed = 0;

  @override
  void initState() {
    super.initState();
    _spinCtrl = AnimationController(
      vsync: this,
      duration: kRouletteSpinDuration,
    );
    _spinCtrl.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted && _spinning) {
        setState(() => _spinning = false);
      }
    });
  }

  @override
  void dispose() {
    _spinCtrl.dispose();
    super.dispose();
  }

  /// Letra bajo la flecha para una rotación dada (función determinista).
  String _letterAt(double rotationRadians) {
    const anglePer = 2 * math.pi / kRouletteAlphabet.length;
    final raw = (-rotationRadians / anglePer - 0.5).floor();
    final idx =
        ((raw % kRouletteAlphabet.length) + kRouletteAlphabet.length) %
            kRouletteAlphabet.length;
    return kRouletteAlphabet[idx];
  }

  /// Rotación de la rueda en cada frame (solo la animación hace girar; en
  /// reposo la rueda se queda posada sobre la letra elegida).
  double get _rotationRadians {
    final seed = _spinning ? _spinSeed : state.letterSeed;
    if (seed <= 0) return 0;
    final target = landingRotationRadians(seed);
    if (!_spinning) return target;
    return target * Curves.easeOutCubic.transform(_spinCtrl.value);
  }

  BastaState get state => ref.watch(bastaControllerProvider);

  /// Letra que se muestra en el centro de la rueda (la que está bajo la
  /// flecha mientras gira; al parar, la letra elegida de la ronda).
  String _hubLetter() {
    if (_spinning) {
      // Durante la espera sincronizada el giro aún no ha arrancado (no se
      // revela la letra antes de tiempo): se muestra el marcador neutro.
      if (_spinCtrl.value <= 0) return '?';
      return _letterAt(_rotationRadians);
    }
    if (state.letter.isNotEmpty) return state.letter;
    if (state.letterSeed > 0) return letterFromSeed(state.letterSeed);
    return '?';
  }

  /// Espera hasta el instante [targetMs] medido en HORA DE SERVIDOR: adapta el
  /// arranque del giro al momento compartido por todos los dispositivos, de
  /// modo que arranquen a la vez aunque reciban la semilla por la red en
  /// momentos distintos.
  ///
  /// La espera está ACOTADA: si el reloj/servidor diverge (offset aún sin
  /// calibrar), nunca se queda bloqueado más de un tope; el giro arranca igual.
  Future<void> _waitUntilServer(int targetMs) async {
    final repo = ref.read(matchRepositoryProvider);
    final now = await repo.serverTimeMillis();
    final delay = targetMs - now;
    if (delay > 0) {
      final capped =
          delay < kRouletteSpinDelay.inMilliseconds * 3 ? delay : 0;
      if (capped > 0) {
        await Future<void>.delayed(Duration(milliseconds: capped));
      }
    }
  }

  Future<void> _spin() async {
    final current = ref.read(bastaControllerProvider);
    if (!current.isHost ||
        current.phase != BastaPhase.letter ||
        _spinning) {
      return;
    }

    final result = LetterRoulette().spin();
    setState(() {
      _spinning = true;
      _spinSeed = result.seed;
    });

    // Publica la semilla + el instante de arranque (hora de servidor) para
    // que el resto de dispositivos anime lo mismo y a la vez.
    await ref.read(bastaControllerProvider.notifier).spinRoulette(result.seed);
    if (!mounted) return;

    // Arranca el giro en el mismo instante de servidor que el resto.
    final startAt = ref.read(bastaControllerProvider).spinStartAt;
    await _waitUntilServer(startAt);
    if (!mounted) return;

    await _spinCtrl.forward(from: 0);
    if (!mounted) return;
    await ref
        .read(bastaControllerProvider.notifier)
        .setLetterHost(result.letter);
  }

  Future<void> _playRemoteSpin(int seed, int startAt) async {
    setState(() {
      _spinning = true;
      _spinSeed = seed;
    });
    await _waitUntilServer(startAt);
    if (!mounted) return;
    _spinCtrl.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final error = state.error;

    // No-host: semilla + instante de arranque llegaron por la red → reproducir
    // la MISMA animación en el mismo instante de servidor.
    final seed = state.letterSeed;
    final startAt = state.spinStartAt;
    if (!state.isHost &&
        seed > 0 &&
        startAt > 0 &&
        seed != _playedSeed &&
        !_spinning) {
      _playedSeed = seed;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_spinning) _playRemoteSpin(seed, startAt);
      });
    }
    // Nueva ronda: la semilla se reinició (0) → lista para volver a animar.
    if (seed == 0 && _playedSeed != 0) {
      _playedSeed = 0;
      if (_spinSeed != 0) _spinSeed = 0;
    }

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
              rotationRadians: _rotationRadians,
              spinning: _spinning,
              visibleLetter: _hubLetter(),
            );
          },
        ),
        const SizedBox(height: 30),
        // Tarjeta de estado inferior (amarilla, girada, "late").
        Center(
          child: Transform.rotate(
            angle: 0.02,
            child: NeoBox(
              color: AppColors.tertiary,
              offset: 6,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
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
        if (state.isHost)
          NeoButton(
            label: context.l10n.bastaLetterSpin,
            icon: Icons.play_arrow,
            expand: true,
            onPressed: _spinning ? null : _spin,
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.outline,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  context.l10n.bastaLetterWaiting,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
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
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                border: Border.all(color: AppColors.stroke, width: 4),
                shape: BoxShape.circle,
              ),
              child: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.stroke,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  visibleLetter,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 22,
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
    // Pico descendente de la flecha en cian.
    final tip =
        Paint()..color = on ? AppColors.primaryContainer : AppColors.stroke;
    final tipPath = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(size.width / 2 - 6, size.height - 9)
      ..lineTo(size.width / 2 + 6, size.height - 9)
      ..close();
    canvas.drawPath(tipPath, tip);
  }

  @override
  bool shouldRepaint(_PointerPainter oldDelegate) => oldDelegate.on != on;
}