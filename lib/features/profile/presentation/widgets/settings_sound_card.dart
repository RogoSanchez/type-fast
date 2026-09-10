import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';

/// Tarjeta de sonido: icono + título/subtítulo existentes + `Switch`.
///
/// Intersección mockup ↔ pantalla: el mockup muestra `Efectos de Sonido`
/// con descripción y switch cian; la pantalla ya tenía
/// `settingsSoundEffects`, `settingsSoundEffectsSubtitle` y
/// `soundEnabled`. Se conserva y se viste con `NeoBox`.
class SettingsSoundCard extends StatelessWidget {
  const SettingsSoundCard({
    super.key,
    required this.value,
    required this.title,
    required this.subtitle,
    required this.onChanged,
  });

  final bool value;
  final String title;
  final String subtitle;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return NeoBox(
      color: AppColors.surfaceContainerLow,
      offset: 4,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primaryContainer.withValues(alpha: 0.12),
              border: Border.all(color: AppColors.stroke, width: 2),
            ),
            child: const Icon(
              Icons.music_note,
              color: AppColors.primaryContainer,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
