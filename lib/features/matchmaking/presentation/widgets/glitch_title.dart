import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/l10n.dart';

/// Título con efecto glitch: bloque decorativo tras un texto con
/// desplazamiento horizontal animado y sombras de colores.
///
/// Se usa en el lobby ("ESPERANDO RIVALES…") y en el duelo mientras se
/// espera a que el resto de jugadores terminen la partida.
class GlitchTitle extends StatefulWidget {
  const GlitchTitle({super.key, this.label});

  /// Texto mostrado con el efecto glitch. Si es `null`, se usa el texto
  /// localizado de "esperando rivales".
  final String? label;

  @override
  State<GlitchTitle> createState() => _GlitchTitleState();
}

class _GlitchTitleState extends State<GlitchTitle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  )..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Bloque decorativo detrás del texto (rotado).
        Transform.rotate(
          angle: -0.02,
          child: Container(
            height: 64,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              border: Border.all(color: AppColors.stroke, width: 4),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadow,
                  offset: Offset(8, 8),
                  blurRadius: 0,
                ),
              ],
            ),
          ),
        ),
        AnimatedBuilder(
          animation: _ctrl,
          builder: (context, child) {
            final v = _ctrl.value;
            final dx = v < 0.2
                ? 2.0
                : v < 0.4
                ? -2.0
                : 0.0;
            return Transform.translate(
              offset: Offset(dx, 0),
              child: Text(
                widget.label ?? context.l10n.lobbyWaitingRivals,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                  color: AppColors.onBackground,
                  shadows: [
                    Shadow(
                      color: AppColors.primaryContainer,
                      offset: Offset(2, 2),
                    ),
                    Shadow(color: AppColors.secondary, offset: Offset(-2, -2)),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
