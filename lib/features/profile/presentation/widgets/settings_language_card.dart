import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_box.dart';

/// Tarjeta de idioma: las filas `es`/`en`/`sr` con sus
/// banderas `SPAIN.webp`/`USA.webp`/`SERBIA.webp` y su `check` de selección.
///
/// La fila activa lleva borde lateral amarillo y check amarillo como en
/// el mockup; la inactiva queda en gris. No se añaden subtítulos ni
/// badges: no existen en la pantalla actual.
class SettingsLanguageCard extends StatelessWidget {
  const SettingsLanguageCard({
    super.key,
    required this.activeCode,
    required this.englishLabel,
    required this.spanishLabel,
    required this.serbianLabel,
    required this.onSelect,
  });

  final String activeCode;
  final String englishLabel;
  final String spanishLabel;
  final String serbianLabel;
  final ValueChanged<String> onSelect;

  Widget _row({
    required bool selected,
    required String flagAsset,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.shadow.withValues(alpha: 0.4)
              : Colors.transparent,
          border: Border(
            left: BorderSide(
              color: selected ? AppColors.tertiary : Colors.transparent,
              width: 4,
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 24,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.stroke, width: 2),
              ),
              child: Image.asset(flagAsset, fit: BoxFit.cover),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label.toUpperCase(),
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                  letterSpacing: 1,
                  color: selected
                      ? AppColors.tertiary
                      : AppColors.onSurfaceVariant,
                ),
              ),
            ),
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.tertiary
                    : AppColors.surfaceContainerHigh,
                border: Border.all(
                  color: selected ? AppColors.stroke : AppColors.outline,
                  width: 2,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check, size: 16, color: AppColors.shadow)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return NeoBox(
      color: AppColors.surfaceContainerLow,
      offset: 4,
      child: Column(
        children: [
          _row(
            selected: activeCode == 'es',
            flagAsset: 'assets/flags/SPAIN.webp',
            label: spanishLabel,
            onTap: () => onSelect('es'),
          ),
          Container(height: 2, color: AppColors.stroke),
          _row(
            selected: activeCode == 'en',
            flagAsset: 'assets/flags/USA.webp',
            label: englishLabel,
            onTap: () => onSelect('en'),
          ),
          Container(height: 2, color: AppColors.stroke),
          _row(
            selected: activeCode == 'sr',
            flagAsset: 'assets/flags/SERBIA.webp',
            label: serbianLabel,
            onTap: () => onSelect('sr'),
          ),
        ],
      ),
    );
  }
}
