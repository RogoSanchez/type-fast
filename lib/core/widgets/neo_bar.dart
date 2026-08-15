import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Barra de progreso con relleno de un solo color y bordes negros
/// (`border-4 border-black`), como en el HUD del gameplay.
class NeoBar extends StatelessWidget {
  const NeoBar({
    super.key,
    required this.progress,
    required this.fillColor,
    this.trackColor = AppColors.surfaceVariant,
    this.height = 10,
    this.borderWidth = 4,
    this.fillLabel,
    this.fillForeground,
  });

  final double progress;
  final Color fillColor;
  final Color trackColor;
  final double height;
  final double borderWidth;
  final String? fillLabel;
  final Color? fillForeground;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: trackColor,
        border: Border.all(color: AppColors.stroke, width: borderWidth),
      ),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: clamped,
              child: Container(
                color: fillColor,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: fillLabel == null
                    ? null
                    : Text(
                        fillLabel!,
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: fillForeground ?? AppColors.onSecondary,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
