import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';

/// Caja de ajuste brutalista: contenedor con borde negro 4px, sombra dura y
/// cabecera con icono-chip y título en mono.
class SettingBox extends StatelessWidget {
  const SettingBox({
    super.key,
    required this.accent,
    required this.accentForeground,
    required this.icon,
    required this.title,
    required this.child,
  });

  final Color accent;
  final Color accentForeground;
  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return NeoBox(
      color: AppColors.surfaceContainer,
      offset: 4,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent,
                  border: Border.all(color: AppColors.stroke, width: 2),
                ),
                child: Icon(icon, size: 18, color: accentForeground),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}