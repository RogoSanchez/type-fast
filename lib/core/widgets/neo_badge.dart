import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Chip/chapa pequeña con borde negro de 2px y sombra de 2px.
class NeoBadge extends StatelessWidget {
  const NeoBadge({
    super.key,
    required this.label,
    this.color = AppColors.primary,
    this.foreground,
    this.borderWidth = 2,
    this.fontSize = 13,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  });

  final String label;
  final Color color;
  final Color? foreground;
  final double borderWidth;
  final double fontSize;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: AppColors.stroke, width: borderWidth),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            offset: Offset(2, 2),
            blurRadius: 0,
          ),
        ],
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontFamily: 'JetBrains Mono',
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
          color: foreground ?? AppColors.onPrimary,
        ),
      ),
    );
  }
}
