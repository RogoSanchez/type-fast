import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Una opción de un selector compartido ([OptionRow]).
class OptionData<T> {
  const OptionData({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// Selector brutalista de una sola elección: fila de chapas cuadradas con
/// borde negro 4px; la activa se rellena con el acento y gana sombra dura.
class OptionRow<T> extends StatelessWidget {
  const OptionRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    required this.accent,
    required this.accentForeground,
  });

  final List<OptionData<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final Color accent;
  final Color accentForeground;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final option in options)
          OptionChip<T>(
            option: option,
            selected: option.value == selected,
            onTap: () => onSelected(option.value),
            accent: accent,
            accentForeground: accentForeground,
          ),
      ],
    );
  }
}

class OptionChip<T> extends StatelessWidget {
  const OptionChip({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
    required this.accent,
    required this.accentForeground,
  });

  final OptionData<T> option;
  final bool selected;
  final VoidCallback onTap;
  final Color accent;
  final Color accentForeground;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? accent : AppColors.surface,
          border: Border.all(
            color: AppColors.stroke,
            width: selected ? 4 : 2,
          ),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: AppColors.shadow,
                    offset: Offset(3, 3),
                    blurRadius: 0,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (option.icon != null) ...[
              Icon(
                option.icon,
                size: 18,
                color: selected
                    ? accentForeground
                    : AppColors.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
            ],
            Text(
              option.label.toUpperCase(),
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: selected
                    ? accentForeground
                    : AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}