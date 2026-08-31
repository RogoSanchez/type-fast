import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../sprint/application/sprint_controller.dart';

/// Palabra cayendo de fondo (tenue), en una partida de Contrarreloj.
///
/// Cuando [active] es `true` es la palabra objetivo: se resalta en cian
/// eléctrico y las letras ya tecleadas se muestran "rellenas" (fondo cian +
/// tinta oscura) para marcar el progreso de tipeo en la propia palabra que
/// cae.
class FallingWordText extends StatelessWidget {
  const FallingWordText({super.key, required this.word, this.active = false});

  final FallingWord word;
  final bool active;

  @override
  Widget build(BuildContext context) {
    if (!active) {
      return Text(
        word.text.toUpperCase(),
        style: const TextStyle(
          fontFamily: 'JetBrains Mono',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: Color.fromARGB(255, 106, 110, 119),
        ),
      );
    }

    final text = word.text.toUpperCase();
    final typed = word.typed;
    return Text.rich(
      TextSpan(
        children: [
          for (var i = 0; i < text.length; i++)
            TextSpan(
              text: text[i],
              style: i < typed
                  ? const TextStyle(
                      color: AppColors.onPrimaryContainer,
                      backgroundColor: AppColors.primaryContainer,
                    )
                  : const TextStyle(color: AppColors.primaryContainer),
            ),
        ],
      ),
      style: const TextStyle(
        fontFamily: 'JetBrains Mono',
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: -1,
      ),
    );
  }
}
