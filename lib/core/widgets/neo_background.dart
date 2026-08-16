import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Fondos decorativos del sistema **Overdrive Mono** (neo-brutalismo):
/// dot-grid, rejilla de líneas y scanlines CRT.

enum NeoBgMode { dots, grid }

/// Fondo brutalista de puntos (`.comic-bg`) o rejilla de líneas (`body`).
///
/// ```dart
/// Scaffold(body: NeoBackground(child: ...))
/// ```
class NeoBackground extends StatelessWidget {
  const NeoBackground({
    super.key,
    required this.child,
    this.mode = NeoBgMode.dots,
    this.spacing = 16,
    this.color = AppColors.surfaceVariant,
    this.opacity = 1,
  });
  final Widget child;
  final NeoBgMode mode;
  final double spacing;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // El fondo se aísla en su propia capa y se cachea: se rasteriza UNA
        // sola vez y se reutiliza como textura durante el scroll, en vez de
        // re-pintarse/re-componerse junto al contenido en cada frame.
        // `isComplex` + `willChange:false` le dicen al RasterCache del motor
        // que el patrón es estático, así que el ahorro es real en todas las
        // pantallas con NeoBackground (mismo efecto que quitarlo, sin perderlo).
        RepaintBoundary(
          child: CustomPaint(
            isComplex: true,
            willChange: false,
            painter: _NeoBgPainter(
              mode: mode,
              spacing: spacing,
              color: color,
              opacity: opacity,
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _NeoBgPainter extends CustomPainter {
  const _NeoBgPainter({
    required this.mode,
    required this.spacing,
    required this.color,
    required this.opacity,
  });

  final NeoBgMode mode;
  final double spacing;
  final Color color;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: opacity);
    switch (mode) {
      case NeoBgMode.dots:
        for (var x = spacing / 2; x < size.width; x += spacing) {
          for (var y = spacing / 2; y < size.height; y += spacing) {
            canvas.drawCircle(Offset(x, y), 1.2, paint);
          }
        }
      case NeoBgMode.grid:
        for (var x = spacing; x < size.width; x += spacing) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
        }
        for (var y = spacing; y < size.height; y += spacing) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
        }
    }
  }

  @override
  bool shouldRepaint(_NeoBgPainter old) =>
      old.mode != mode ||
      old.spacing != spacing ||
      old.color != color ||
      old.opacity != opacity;
}

/// Overlay de scanlines CRT (`.scanlines`), opcional sobre el fondo.
class ScanlineOverlay extends StatelessWidget {
  const ScanlineOverlay({super.key, this.opacity = 0.5});

  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      // Mismo criterio que el fondo: capa aislada y cacheada para no
      // recomponer las scanlines junto al contenido al hacer scroll.
      child: RepaintBoundary(
        child: CustomPaint(
          isComplex: true,
          willChange: false,
          painter: _ScanlinePainter(opacity: opacity),
        ),
      ),
    );
  }
}

class _ScanlinePainter extends CustomPainter {
  const _ScanlinePainter({required this.opacity});

  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withValues(alpha: 0.1 * opacity);
    const step = 4.0;
    for (var y = step / 2; y < size.height; y += step) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, step / 2), paint);
    }
  }

  @override
  bool shouldRepaint(_ScanlinePainter old) => old.opacity != opacity;
}
