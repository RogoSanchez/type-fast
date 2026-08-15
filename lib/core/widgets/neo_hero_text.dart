import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Texto hero con sombra dura offset negra (`drop-shadow-[4px_4px_0px_#000]`).
class NeoHeroText extends StatelessWidget {
  const NeoHeroText(
    this.text, {
    super.key,
    required this.fontSize,
    this.color = AppColors.primaryContainer,
    this.shadow = 4,
    this.textAlign = TextAlign.center,
    this.italic = true,
    this.uppercase = true,
    this.maxLines,
  });

  final String text;
  final double fontSize;
  final Color color;
  final double shadow;
  final TextAlign textAlign;
  final bool italic;
  final bool uppercase;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return Text(
      uppercase ? text.toUpperCase() : text,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      textAlign: textAlign,
      style: TextStyle(
        fontFamily: 'JetBrains Mono',
        fontSize: fontSize,
        height: 1.1,
        fontWeight: FontWeight.w800,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        letterSpacing: -2,
        color: color,
        shadows: [
          Shadow(
            color: AppColors.shadow,
            offset: Offset(shadow, shadow),
            blurRadius: 0,
          ),
        ],
      ),
    );
  }
}
