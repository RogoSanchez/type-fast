import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../sprint/application/sprint_controller.dart';

/// Indicador de tipeo por caracteres (5 segmentos) bajo la palabra hero.
class TypingIndicator extends StatelessWidget {
  const TypingIndicator({super.key, required this.word});

  final FallingWord? word;

  @override
  Widget build(BuildContext context) {
    final typed = word?.typed ?? 0;
    const segments = 5;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < segments; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Container(
            width: 28,
            height: 6,
            color: i < typed
                ? AppColors.primaryContainer
                : AppColors.surfaceVariant,
          ),
        ],
      ],
    );
  }
}